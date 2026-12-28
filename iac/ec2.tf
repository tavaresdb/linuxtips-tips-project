// EC2 for self-hosted runner
module "runner" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 6.0"

  name = "${var.project_name}-runner"

  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.small"
  subnet_id                   = module.vpc.private_subnets[0]
  create_security_group       = false  
  vpc_security_group_ids      = [aws_security_group.security_group_app.id]

  associate_public_ip_address = false

  create_iam_instance_profile = true
  iam_role_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }
  
  ami_ssm_parameter = null

  user_data = templatefile(
    "${path.module}/scripts/runner-user-data.sh",
    {
      runner_version = "2.338.2"
    }
  )

  metadata_options = {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  tags = var.common_tags

  ignore_ami_changes = true
}