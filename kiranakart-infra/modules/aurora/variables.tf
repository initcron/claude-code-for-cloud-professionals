variable "name" {
  description = "kk-<env>-aps1-<purpose>, for example kk-dev-aps1-core-db"
  type        = string
}
variable "vpc_id" {
  description = "VPC that holds the data subnets"
  type        = string
}
variable "subnet_ids" {
  description = "Data (isolated) subnets from modules/network, one per AZ"
  type        = list(string)
}
variable "allowed_security_group_ids" {
  description = "Security groups that may reach the database on 3306 (the ECS tasks)"
  type        = list(string)
}
variable "kms_key_alias" {
  description = "KMS alias for storage, secrets and logs (confidential data uses alias/kk-data)"
  type        = string
  default     = "alias/kk-data"
}
variable "database_name" {
  description = "Initial database created in the cluster"
  type        = string
  default     = "kkcore"
}
variable "engine_version" {
  description = "Aurora MySQL engine version; null lets AWS pick the current default"
  type        = string
  default     = null
}
variable "instance_class" {
  description = "Instance class for every cluster instance"
  type        = string
  default     = "db.r6g.large"
}
variable "instance_count" {
  description = "Cluster instances (one writer plus readers); use 2 or more in prod"
  type        = number
  default     = 2
}
variable "backup_retention_days" {
  description = "Automated backup retention in days"
  type        = number
  default     = 14
}
variable "backtrack_window_seconds" {
  description = "Aurora MySQL backtrack window; 86400 is 24 hours (supported on Aurora MySQL 3)"
  type        = number
  default     = 86400
}
variable "deletion_protection" {
  description = "Stays true; destroying a cluster means turning it off first, on purpose"
  type        = bool
  default     = true
}
variable "tags" {
  description = "Owner, CostCentre, DataClass"
  type        = map(string)
}
