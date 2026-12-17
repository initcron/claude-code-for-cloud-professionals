# Chapter 7: order events for kk-core (option B in docs/adr/ADR-001.md).
module "order_events_queue" {
  source        = "./modules/sqs"
  name          = "kk-${var.env}-aps1-order-events"
  kms_key_alias = "alias/kk-data"
  tags          = { Owner = "orders-team", CostCentre = "ORD", DataClass = "confidential" }
}
