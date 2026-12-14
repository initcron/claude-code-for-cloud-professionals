variable "name" {
  description = "Name prefix, for example kk-prod"
  type        = string
}
variable "cidr" {
  description = "VPC CIDR, a /16 (spec: 10.40.0.0/16)"
  type        = string
}
variable "azs" {
  description = "Three availability zones in one region"
  type        = list(string)
}
variable "env" {
  description = "dev, staging or prod; prod gets one NAT gateway per AZ"
  type        = string
}
variable "flow_log_bucket_arn" {
  description = "ARN of the central log bucket for VPC flow logs; null turns flow logs off (tests only)"
  type        = string
  default     = null
}
variable "tags" {
  description = "Tags for every resource in the module"
  type        = map(string)
  default     = {}
}
