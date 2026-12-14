variable "name" {
  description = "kk-<env>-aps1-<purpose>, for example kk-dev-aps1-core"
  type        = string
}
variable "vpc_id" {
  description = "VPC from modules/network"
  type        = string
}
variable "vpc_cidr" {
  description = "VPC CIDR; tasks may reach 3306 and the VPC endpoints inside it"
  type        = string
}
variable "public_subnet_ids" {
  description = "Public subnets, for the load balancer only"
  type        = list(string)
}
variable "private_subnet_ids" {
  description = "Private subnets, where every task runs"
  type        = list(string)
}
variable "certificate_arn" {
  description = "ACM certificate for the HTTPS listener on 443"
  type        = string
}
variable "image" {
  description = "Container image for kk-core, with a tag or digest"
  type        = string
}
variable "container_port" {
  description = "Port the web container listens on"
  type        = number
  default     = 8080
}
variable "health_check_path" {
  description = "ALB health check path, see docs/smoke-contract.md"
  type        = string
  default     = "/healthz"
}
variable "queue_url" {
  description = "Order events queue URL from modules/sqs"
  type        = string
}
variable "queue_arn" {
  description = "Order events queue ARN from modules/sqs"
  type        = string
}
variable "db_endpoint" {
  description = "Aurora writer endpoint from modules/aurora"
  type        = string
}
variable "db_name" {
  description = "Database name from modules/aurora"
  type        = string
}
variable "db_secret_arn" {
  description = "Secrets Manager secret with the Aurora master credentials"
  type        = string
}
variable "kms_key_alias" {
  description = "KMS alias for logs and the database secret (confidential data uses alias/kk-data)"
  type        = string
  default     = "alias/kk-data"
}
variable "cpu" {
  description = "Task CPU units"
  type        = number
  default     = 512
}
variable "memory" {
  description = "Task memory in MiB"
  type        = number
  default     = 1024
}
variable "web_desired_count" {
  description = "Web tasks; use at least 3 in prod so each AZ has one"
  type        = number
  default     = 2
}
variable "worker_desired_count" {
  description = "Worker tasks that read the order events queue"
  type        = number
  default     = 1
}
variable "log_retention_days" {
  description = "CloudWatch log retention"
  type        = number
  default     = 365
}
variable "tags" {
  description = "Owner, CostCentre, DataClass"
  type        = map(string)
}
