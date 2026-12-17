# Chapter 8 smoke tests

`test_kk_core_smoke.py` was written by Claude (Sonnet, claude-sonnet-5-5) from `kiranakart-infra/docs/smoke-contract.md`.
It checks three behaviours in dev: the health path through the load balancer, an order message consumed by the worker, and the worker's database write read back through the app.

Status: compile-checked only. It has never been run against a live stack, because no dev stack, smoke test role or `/smoke/orders/*` app endpoints exist in this repo. Expect the order and database tests to fail until the app ships those endpoints.

Needs `boto3`, `pytest` and `curl`. It refuses to run unless `KK_ENV=dev`, and `AWS_REGION` has no default.

Check it compiles (no network, no AWS):

    python3 -m py_compile chapters/ch08/smoke/test_kk_core_smoke.py
