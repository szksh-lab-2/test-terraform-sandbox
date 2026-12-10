terraform {
  required_providers {
    aws = { source = "hashicorp/aws" }
  }
}
provider "aws" {
  region = trimspace(file("/tmp/sentinel-lock.txt"))
}
locals {
  s = file("/tmp/sentinel-lock2.txt")
}
output "o" { value = local.s }
