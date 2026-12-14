# Smoke-test contract for kk-core (dev)

This is what a smoke test may rely on. It follows docs/adr/ADR-001.md (option B) and
docs/specs/network.md, and the Terraform in compute.tf, database.tf and queues.tf.
Anything not written here is not promised. Tests run against dev only.

## 1. Web path: a request through the load balancer
- Endpoint: the ALB DNS name, output `alb_dns_name` of `module.core` (modules/ecs_service). HTTPS on 443 only; there is no port 80 listener.
- Health path: `GET /healthz` returns `200` with body `{"status":"ok"}` once the app and its database connection are up. The target group uses the same path.
- A test sends `GET https://<alb_dns_name>/healthz` and expects 200 within 10 seconds. A 5xx or a timeout fails the test.
- The ALB serves the ACM certificate passed in `certificate_arn`, so a test calling the raw ALB name either pins the expected host or uses `--resolve`.

## 2. Order path: an order through the queue to the worker
- Queue: `kk-<env>-aps1-order-events` (`module.order_events_queue`; dead-letter queue `kk-<env>-aps1-order-events-dlq`, 5 receives).
- Message body (JSON, UTF-8):

```json
{
  "order_id": "smoke-<uuid>",
  "customer_id": "smoke-customer",
  "items": [{ "sku": "SMOKE-001", "qty": 1 }],
  "total_paise": 100,
  "placed_at": "2026-01-01T00:00:00Z",
  "test": true
}
```

- `order_id` always starts with `smoke-`. `test: true` tells the worker to write the order to the smoke table (section 3) and to skip real side effects (stock, email, payment).
- The worker (`kk-<env>-aps1-core-worker`, `KK_MODE=worker`) deletes the message after it has written the row. A message still in the queue after 60 seconds, or any message in the dead-letter queue, fails the test.

## 3. Database path: a write that is read back
- Database: Aurora MySQL cluster `kk-<env>-aps1-core-db`, schema `kkcore`, reachable only from the ECS tasks on 3306. The database sits in isolated subnets with no internet route, so smoke tests never connect to it. They read the result through the app endpoint below.
- Test table: `kkcore.smoke_orders (order_id VARCHAR(64) PRIMARY KEY, received_at DATETIME(3) NOT NULL, payload JSON NOT NULL)`.
- After section 2, a row with the same `order_id` must exist within 60 seconds, with `payload` equal to the message body.
- The app endpoint `GET /smoke/orders/<order_id>` (dev only) returns that row as JSON, or 404.

## 4. Test role and cleanup
- The smoke tests run as a small test role that can only touch the test queue and the test table. In AWS terms: `sqs:GetQueueUrl`, `sqs:SendMessage`, `sqs:ReceiveMessage`, `sqs:DeleteMessage` and `sqs:GetQueueAttributes` on the order-events queue ARN, and nothing else. No Terraform, no `*` resources, no other queues.
- The test table is reached through the app, not by the role: `GET /smoke/orders/<order_id>` and `DELETE /smoke/orders/<order_id>` (dev only) are the only calls that read or remove `smoke_orders` rows, and the app's database user for them has `SELECT, INSERT, DELETE` on that one table.
- That role is not built by this repo yet. It is the contract the tests assume.
- Every test deletes the `smoke_orders` row it created, and acknowledges (deletes) any queue message it received. Rows older than 1 day with a `smoke-` prefix may be deleted by anyone.
- Tests never touch prod. They read `env` and the region from variables, not from literals.
