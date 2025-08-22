terraform {
  required_providers {
    incus = {
      source  = "lxc/incus"
      version = "0.2.0"
    }
  }
}

provider "incus" {
  accept_remote_certificate = true
  remote {
    name    = "default"
    scheme  = "https"
    address = var.endpoint_address
    port    = var.endpoint_port
    default = true
  }
}