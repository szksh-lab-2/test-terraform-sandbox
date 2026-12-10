terraform {
  required_providers {
    google = { source = "hashicorp/google" }
  }
}
provider "google" {
  project = "dummy-project-tfsandbox"
}
data "google_storage_bucket" "b" {
  name = "gcp-public-data-landsat"
}
