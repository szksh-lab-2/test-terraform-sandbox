output "own_file" {
  value = file("${path.module}/data.txt")
}
