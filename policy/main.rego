package main

deny contains msg if {
  input.resource.aws_instance.x
  msg := "conftest evaluated the policy"
}
