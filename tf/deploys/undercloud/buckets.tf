resource "incus_storage_bucket" "tf_state" {
  name = "tf-state"
  pool = incus_storage_pool.local.name
  lifecycle {
    prevent_destroy = true
  }
}