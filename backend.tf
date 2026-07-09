terraform {
  backend "s3" {
    bucket       = "my-tf-state-demo-today"
    key          = "terraform.tfstate"
    region       = "ap-south-2"
    encrypt      = true
    use_lockfile = true
  }
}