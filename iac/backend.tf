terraform {
  backend "s3" {
    bucket       = "descomplicando-terraform-mesa-tavares"
    key          = "tips-project/terraform.tfstate"
    region       = "us-east-2"
    use_lockfile = true
  }
}