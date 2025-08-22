module "test" {
  source = "../../modules/server_instances"
  instances = [
    {
      name  = "ubuntu-test1",
      image = "images:ubuntu/22.04",
    },
    {
      name  = "ubuntu-test2",
      image = "images:ubuntu/22.04",
    },
    {
      name  = "ubuntu-test3",
      image = "images:ubuntu/22.04",
    },
  ]
}