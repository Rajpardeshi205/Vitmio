terraform {
  backend "s3" {
    bucket       = "vitmio-terraform-state-raj-2026"
    key          = "vitmio/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
