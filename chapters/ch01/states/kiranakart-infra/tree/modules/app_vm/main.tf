variable "name" { type = string }
variable "instance_type" { type = string }
variable "count_per_az" { type = number }
variable "subnet_ids" { type = list(string) }
resource "aws_instance" "this" {
  count         = var.count_per_az * length(var.subnet_ids)
  ami           = "ami-0abcdef1234567890"
  instance_type = var.instance_type
  subnet_id     = var.subnet_ids[count.index % length(var.subnet_ids)]
  root_block_device {
    volume_type = "gp2"
    volume_size = 200
  }
  tags = { Name = "${var.name}-${count.index}" }
}
