module "checkout" {
  source        = "./modules/app_vm"
  name          = "checkout"
  instance_type = "m5.xlarge"
  count_per_az  = 2
  subnet_ids    = aws_subnet.private[*].id
}
module "inventory" {
  source        = "./modules/app_vm"
  name          = "inventory"
  instance_type = "m5.large"
  count_per_az  = 1
  subnet_ids    = aws_subnet.private[*].id
}
# TEMP: load test box for Diwali sale, remove after 5 Nov
resource "aws_instance" "loadtest" {
  ami           = "ami-0abcdef1234567890"
  instance_type = "c5.4xlarge"
  subnet_id     = aws_subnet.private[0].id
  tags          = { Name = "loadtest-temp" }
}
