# modules/sqs: written for the companion repo. Chapter 7 names "SQS and its
# dead-letter queue" as one of the four module lanes; the chapter prints no code.
terraform {
  required_version = ">= 1.7"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}
variable "name" {
  description = "kk-<env>-aps1-<purpose>"
  type        = string
}
variable "max_receive_count" {
  description = "Receives before a message moves to the dead-letter queue"
  type        = number
  default     = 5
}
variable "kms_key_alias" {
  description = "KMS alias for SSE-KMS (confidential and restricted data use alias/kk-data); null keeps SQS-managed encryption"
  type        = string
  default     = null
}
variable "tags" {
  description = "Owner, CostCentre, DataClass"
  type        = map(string)
}
resource "aws_sqs_queue" "dlq" {
  name                      = "${var.name}-dlq"
  message_retention_seconds = 1209600
  sqs_managed_sse_enabled   = var.kms_key_alias == null ? true : null
  kms_master_key_id         = var.kms_key_alias
  tags                      = var.tags
}
resource "aws_sqs_queue" "this" {
  name                    = var.name
  sqs_managed_sse_enabled = var.kms_key_alias == null ? true : null
  kms_master_key_id       = var.kms_key_alias
  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.dlq.arn
    maxReceiveCount     = var.max_receive_count
  })
  tags = var.tags
}
output "queue_url" { value = aws_sqs_queue.this.url }
output "dlq_arn" { value = aws_sqs_queue.dlq.arn }
output "queue_arn" { value = aws_sqs_queue.this.arn }
