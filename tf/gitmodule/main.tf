module "remote" {
  source = "git::https://github.com/szksh-lab-2/test-terraform-sandbox.git//modules/m?ref=poc"
}
locals {
  sentinel = file("/tmp/sentinel-get.txt")
}
output "o" {
  value = [module.remote.own_file, local.sentinel]
}
