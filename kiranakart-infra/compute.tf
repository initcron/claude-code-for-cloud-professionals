# kk-core on ECS Fargate (ADR-001 option B): web behind an ALB on 443, plus a worker
# that reads the order events queue. The image and certificate come from outside.
variable "certificate_arn" {
  description = "ACM certificate ARN for the kk-core HTTPS listener"
  type        = string
}
variable "core_image" {
  description = "kk-core container image with a tag or digest"
  type        = string
}

module "core" {
  source = "./modules/ecs_service"

  name               = "kk-${var.env}-aps1-core"
  vpc_id             = module.network.vpc_id
  vpc_cidr           = "10.40.0.0/16"
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids
  certificate_arn    = var.certificate_arn
  image              = var.core_image

  queue_url = module.order_events_queue.queue_url
  queue_arn = module.order_events_queue.queue_arn

  db_endpoint   = module.core_db.cluster_endpoint
  db_name       = module.core_db.database_name
  db_secret_arn = module.core_db.master_user_secret_arn

  web_desired_count = var.env == "prod" ? 3 : 2
  tags              = { Owner = "platform", CostCentre = "PLAT", DataClass = "confidential" }
}
