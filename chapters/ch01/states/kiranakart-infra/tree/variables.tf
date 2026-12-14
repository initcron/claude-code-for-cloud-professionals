variable "region" {
  type    = string
  default = "ap-south-1"
}
variable "azs" {
  type    = list(string)
  default = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
}
variable "env" {
  type    = string
  default = "prod"
}
