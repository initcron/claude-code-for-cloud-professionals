"""Smoke tests for kk-core (dev only). Contract: docs/smoke-contract.md.

Behaviour, not resource existence:
  1. web:   GET https://<alb>/healthz returns 200 {"status":"ok"} within 10 s
  2. order: an order sent to the SQS queue is consumed by the worker
  3. db:    the worker's write shows up in kkcore.smoke_orders (read via the app)

Run (needs the smoke test role's credentials, see contract section 4):
  KK_ENV=dev AWS_REGION=ap-south-1 \
  KK_ALB_DNS_NAME=<module.core alb_dns_name> KK_HOST=<name on the ACM cert> \
  python3 -m pytest -q tests/smoke

KK_ENV and AWS_REGION have no defaults on purpose (CLAUDE.md: never hard-code
region or env). The tests refuse to run unless KK_ENV is "dev".
"""
import json
import os
import socket
import subprocess
import time
import uuid
from datetime import datetime, timezone

import boto3
import pytest
from botocore.exceptions import ClientError

WEB_TIMEOUT_S = 10
WORKER_TIMEOUT_S = 60
POLL_S = 2


def _require(name):
    val = os.environ.get(name)
    if not val:
        pytest.exit(f"smoke tests need {name} to be set", returncode=2)
    return val


@pytest.fixture(scope="session")
def cfg():
    env = _require("KK_ENV")
    if env != "dev":
        pytest.exit(f"smoke tests run against dev only, got KK_ENV={env}", returncode=2)
    region = _require("AWS_REGION")
    return {
        "env": env,
        "region": region,
        "alb": _require("KK_ALB_DNS_NAME"),
        # The ALB serves the ACM cert, so the request must carry the cert's host.
        "host": _require("KK_HOST"),
        "queue_name": f"kk-{env}-aps1-order-events",
    }


@pytest.fixture(scope="session")
def sqs(cfg):
    return boto3.client("sqs", region_name=cfg["region"])


@pytest.fixture(scope="session")
def queue_url(cfg, sqs):
    return sqs.get_queue_url(QueueName=cfg["queue_name"])["QueueUrl"]


def http(cfg, method, path, timeout):
    """curl with --resolve: TLS and Host use the cert's name, TCP goes to the ALB.
    Returns (status, body). status 0 means timeout or connection failure."""
    ip = socket.gethostbyname(cfg["alb"])
    url = f"https://{cfg['host']}{path}"
    cmd = [
        "curl", "-sS", "-X", method, "--max-time", str(timeout),
        "--resolve", f"{cfg['host']}:443:{ip}",
        "-o", "-", "-w", "\n%{http_code}", url,
    ]
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout + 5)
    if r.returncode != 0:
        return 0, r.stderr
    body, _, code = r.stdout.rpartition("\n")
    return int(code), body


def get_order_row(cfg, order_id):
    status, body = http(cfg, "GET", f"/smoke/orders/{order_id}", 10)
    if status == 404:
        return None
    assert status == 200, f"GET /smoke/orders/{order_id} -> {status}: {body[:200]}"
    return json.loads(body)


def wait_for(fn, timeout_s):
    deadline = time.monotonic() + timeout_s
    while True:
        result = fn()
        if result:
            return result
        if time.monotonic() >= deadline:
            return None
        time.sleep(POLL_S)


# 1. Web path ---------------------------------------------------------------

def test_request_through_alb_is_healthy(cfg):
    start = time.monotonic()
    status, body = http(cfg, "GET", "/healthz", WEB_TIMEOUT_S)
    elapsed = time.monotonic() - start
    assert status == 200, f"/healthz -> {status} after {elapsed:.1f}s: {body[:200]}"
    assert json.loads(body) == {"status": "ok"}
    assert elapsed < WEB_TIMEOUT_S


def test_alb_has_no_port_80_listener(cfg):
    # Contract: HTTPS on 443 only. Nothing should answer plain HTTP.
    ip = socket.gethostbyname(cfg["alb"])
    with pytest.raises(OSError):
        socket.create_connection((ip, 80), timeout=5).close()


# 2 + 3. Order path and database path ---------------------------------------

@pytest.fixture(scope="module")
def order(cfg, sqs, queue_url):
    """Send one smoke order; always delete the row it created afterwards."""
    order_id = f"smoke-{uuid.uuid4()}"
    body = {
        "order_id": order_id,
        "customer_id": "smoke-customer",
        "items": [{"sku": "SMOKE-001", "qty": 1}],
        "total_paise": 100,
        "placed_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "test": True,
    }
    sqs.send_message(QueueUrl=queue_url, MessageBody=json.dumps(body))
    yield body
    status, _ = http(cfg, "DELETE", f"/smoke/orders/{order_id}", 10)
    assert status in (200, 204, 404), f"cleanup DELETE returned {status}"


def test_worker_writes_order_to_database(cfg, order):
    row = wait_for(lambda: get_order_row(cfg, order["order_id"]), WORKER_TIMEOUT_S)
    assert row is not None, (
        f"no smoke_orders row for {order['order_id']} within {WORKER_TIMEOUT_S}s: "
        "worker did not process the message, or could not write to Aurora"
    )
    assert row["order_id"] == order["order_id"]
    payload = row["payload"]
    if isinstance(payload, str):  # JSON column may come back as text
        payload = json.loads(payload)
    assert payload == order, "stored payload differs from the message body"
    assert row["received_at"], "received_at missing"


def test_worker_acknowledged_the_message(cfg, sqs, queue_url, order):
    # Row exists => worker has handled it; it must also have deleted the message.
    assert wait_for(lambda: get_order_row(cfg, order["order_id"]), WORKER_TIMEOUT_S)

    def drained():
        a = sqs.get_queue_attributes(
            QueueUrl=queue_url,
            AttributeNames=[
                "ApproximateNumberOfMessages",
                "ApproximateNumberOfMessagesNotVisible",
            ],
        )["Attributes"]
        return (
            int(a["ApproximateNumberOfMessages"]) == 0
            and int(a["ApproximateNumberOfMessagesNotVisible"]) == 0
        )

    # Counts are approximate and cover all messages, so a busy dev queue can
    # false-fail this; it is the contract's "still in the queue after 60 s" check.
    assert wait_for(drained, WORKER_TIMEOUT_S), "message still in the queue after 60s"


def test_dead_letter_queue_is_empty(cfg, sqs):
    # Contract: any message in the DLQ fails the test. The test role (section 4)
    # is scoped to the order-events queue ARN only, so this needs a wider role.
    try:
        url = sqs.get_queue_url(QueueName=f"{cfg['queue_name']}-dlq")["QueueUrl"]
        n = int(
            sqs.get_queue_attributes(
                QueueUrl=url, AttributeNames=["ApproximateNumberOfMessages"]
            )["Attributes"]["ApproximateNumberOfMessages"]
        )
    except ClientError as e:
        if e.response["Error"]["Code"] in ("AccessDenied", "AccessDeniedException"):
            pytest.skip("test role cannot read the DLQ (contract section 4 grants the main queue only)")
        raise
    assert n == 0, f"{n} message(s) in the dead-letter queue"


def test_cleanup_endpoint_removes_row(cfg, order):
    assert wait_for(lambda: get_order_row(cfg, order["order_id"]), WORKER_TIMEOUT_S)
    status, _ = http(cfg, "DELETE", f"/smoke/orders/{order['order_id']}", 10)
    assert status in (200, 204)
    assert get_order_row(cfg, order["order_id"]) is None
