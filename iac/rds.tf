// RDS for PostgreSQL
module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.0"

  identifier = "${var.project_name}-postgresql"

  engine                   = "postgres"
  engine_version           = "17"
  engine_lifecycle_support = "open-source-rds-extended-support-disabled"
  family                   = "postgres17" # DB parameter group
  major_engine_version     = "17"         # DB option group
  instance_class           = "db.t4g.micro"

  allocated_storage        = 20
  max_allocated_storage    = 100

  db_name                  = "demo"
  username                 = "u_postgresql"
  port                     = 5432

  multi_az                 = false
  db_subnet_group_name     = module.vpc.database_subnet_group
  vpc_security_group_ids   = [aws_security_group.security_group_db.id]

  maintenance_window       = "Mon:00:00-Mon:03:00"
  backup_window            = "03:00-06:00"
  backup_retention_period  = 1

  parameters = [
    {
      name  = "client_encoding"
      value = "utf8"
    }
  ]

  tags = var.common_tags
}