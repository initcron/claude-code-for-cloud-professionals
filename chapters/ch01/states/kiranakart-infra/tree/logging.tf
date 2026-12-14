resource "aws_cloudwatch_log_group" "app" {
  name = "/kiranakart/${var.env}/app"
  # retention_in_days not set
}
resource "aws_s3_bucket" "order_exports" {
  bucket = "kiranakart-order-exports-${var.env}"
}
