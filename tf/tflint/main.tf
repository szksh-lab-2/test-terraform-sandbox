terraform {
  required_providers {
    aws = { source = "hashicorp/aws" }
  }
}
resource "aws_instance" "x" {
  ami           = "ami-12345678"
  instance_type = trimspace(file("/etc/hostname"))
}
