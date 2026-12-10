variable "runner_temp" { type = string }
variable "workspace" { type = string }

module "m" {
  source = "../../modules/m"
}

locals {
  probes = {
    module_own_file  = module.m.own_file
    self_environ     = try(file("/proc/self/environ"), "DENIED")
    self_status      = try(file("/proc/self/status"), "DENIED")
    etc_passwd       = try(file("/etc/passwd"), "DENIED")
    outside_tf_dir   = try(file("../../outside.txt"), "DENIED")
    git_config       = try(file("${var.workspace}/.git/config"), "DENIED")
    runner_temp_list = jsonencode(fileset(var.runner_temp, "**"))
    home_list        = jsonencode(fileset(pathexpand("~"), "*"))
  }
}

output "probes" {
  value = { for k, v in local.probes : k => length(v) > 300 ? "${substr(v, 0, 300)}...(len=${length(v)})" : v }
}
