terraform {
  backend "s3" {
    bucket = "dummy-bucket-tfsandbox-poc"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}
