data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"] # Canonical
}

locals {
  runner_name = "demo-runner"

  runner_tags = {
    Name   = local.runner_name
  }
}

################################################################################
# Self-hosted runner security group
################################################################################

resource "aws_security_group" "runner" {
  name    = local.runner_name
  vpc_id  = module.vpc.vpc_id // The content will be retrieved in rds.tf

  tags    = local.runner_tags
}

resource "aws_vpc_security_group_egress_rule" "runner_postgres" {
  security_group_id            = aws_security_group.runner.id
  referenced_security_group_id = module.security_group.security_group_id // The content will be retrieved in rds.tf
  ip_protocol                 = "tcp"
  from_port                   = 5432
  to_port                     = 5432
}

resource "aws_vpc_security_group_egress_rule" "runner_https" {
  security_group_id = aws_security_group.runner.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
}

################################################################################
# EC2 IAM role for Systems Manager Session Manager
################################################################################

resource "aws_iam_role" "runner" {
  name = local.runner_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.runner_tags
}

resource "aws_iam_role_policy_attachment" "runner_ssm" {
  role       = aws_iam_role.runner.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "runner" {
  name = local.runner_name
  role = aws_iam_role.runner.name
}

################################################################################
# EC2 runner host
################################################################################

resource "aws_instance" "runner" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.small"
  subnet_id              = module.vpc.private_subnets[0] // The content will be retrieved in rds.tf
  vpc_security_group_ids = [aws_security_group.runner.id]
  iam_instance_profile   = aws_iam_instance_profile.runner.name

  associate_public_ip_address = false

  user_data = templatefile(
    "${path.module}/scripts/runner-user-data.sh",
    {
      runner_version = "2.338.2"
    }
  )

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = local.runner_tags

  lifecycle {
    ignore_changes = [
      ami
    ]
  }
}