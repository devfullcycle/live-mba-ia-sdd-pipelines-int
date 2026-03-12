terraform {
  backend "s3" {
    use_lockfile = true
    key          = "veronez-io/terraform.tfstate"
    region       = "us-east-1"
  }
}
