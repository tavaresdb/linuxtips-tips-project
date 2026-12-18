data "aws_availability_zones" "available" {}

locals {
  db_name     = "demo-postgresql"

  vpc_cidr = "10.0.0.0/16"
  azs      = slice(data.aws_availability_zones.available.names, 0, 3)

  db_tags = {
    Name   = local.db_name
  }
}

################################################################################
# RDS Module
################################################################################

module "db" {
  source  = "terraform-aws-modules/rds/aws"
  version = "~> 6.0"

  identifier = local.db_name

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
  vpc_security_group_ids   = [module.security_group.security_group_id]

  maintenance_window       = "Mon:00:00-Mon:03:00"
  backup_window            = "03:00-06:00"
  backup_retention_period  = 1

  parameters = [
    {
      name  = "client_encoding"
      value = "utf8"
    }
  ]

  tags = local.db_tags
}

################################################################################
# Supporting Resources
################################################################################

module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = local.db_name
  cidr = local.vpc_cidr

  azs              = local.azs
  public_subnets   = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k)]
  private_subnets  = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k + 3)]
  database_subnets = [for k, v in local.azs : cidrsubnet(local.vpc_cidr, 8, k + 6)]

  enable_nat_gateway     = true
  single_nat_gateway     = false
  one_nat_gateway_per_az = true

  create_database_subnet_group = true

  tags = local.db_tags
}

module "security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = local.db_name
  vpc_id      = module.vpc.vpc_id

  ingress_with_cidr_blocks = [
    {
      from_port   = 5432
      to_port     = 5432
      protocol    = "tcp"
      description = "PostgreSQL access from within VPC"
      cidr_blocks = module.vpc.vpc_cidr_block
    },
  ]

  tags = local.db_tags
}