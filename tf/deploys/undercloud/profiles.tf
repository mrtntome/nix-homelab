resource "incus_profile" "default" {
  name = "default"
}

resource "incus_profile" "bridged_nic" {
  name = "bridged-nic"
  device {
    name = "eth0"
    type = "nic"
    properties = {
      nictype = "bridged"
      parent  = "br50"
    }
  }
  lifecycle {
    prevent_destroy = true
  }
}

resource "incus_profile" "rootfs" {
  name = "rootfs"
  device {
    type = "disk"
    name = "root"

    properties = {
      pool = "local"
      path = "/"
      size = "${var.rootfs_size}GB"
    }
  }
  lifecycle {
    prevent_destroy = true
  }
}
