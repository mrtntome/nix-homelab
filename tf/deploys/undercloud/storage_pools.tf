resource "incus_storage_pool" "local" {
  name   = "local"
  driver = "btrfs"

  lifecycle {
    prevent_destroy = true
  }
}