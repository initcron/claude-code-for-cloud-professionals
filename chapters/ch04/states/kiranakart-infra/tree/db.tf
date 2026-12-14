resource "aws_db_instance" "orders" {
  identifier                  = "kk-sandbox-aps1-orders"
  engine                      = "postgres"
  instance_class              = "db.t4g.micro"
  allocated_storage           = 20
  username                    = "kkadmin"
  manage_master_user_password = true
  skip_final_snapshot         = true
  deletion_protection         = true

  lifecycle {
    prevent_destroy = true
  }
}
