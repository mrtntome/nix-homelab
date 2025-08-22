module "test" {
  source = "../../modules/server_instances"
  instances = [
    {
      name  = "provisory",
      image = "images:nixos/24.11",
      type = "virtual-machine"
      config = {
        "limits.cpu" = 2
        "limits.memory" = "2GiB"
        "security.secureboot" = false
      }
    },
  ]
}