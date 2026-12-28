// Security group for RDS
resource "aws_security_group" "security_group_db" {
  name        = "${var.project_name}-postgresql"
  vpc_id      = module.vpc.vpc_id

  tags = var.common_tags
}

resource "aws_vpc_security_group_ingress_rule" "db_pg" {
  security_group_id            = aws_security_group.security_group_db.id
  referenced_security_group_id = aws_security_group.security_group_app.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  description = "PostgreSQL access from app"
}

// Security group for EC2
resource "aws_security_group" "security_group_app" {
  name        = "${var.project_name}-app"
  vpc_id      = module.vpc.vpc_id

  tags = var.common_tags
}

resource "aws_vpc_security_group_egress_rule" "app_http" {
  security_group_id = aws_security_group.security_group_app.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  description = "HTTP outbound access"
}

resource "aws_vpc_security_group_egress_rule" "app_https" {
  security_group_id = aws_security_group.security_group_app.id

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  description = "HTTPS outbound access"
}

resource "aws_vpc_security_group_egress_rule" "app_pg" {
  security_group_id            = aws_security_group.security_group_app.id
  referenced_security_group_id = aws_security_group.security_group_db.id

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  description = "Allow application outbound access to PostgreSQL"
}