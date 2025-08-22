resource "incus_instance" "server_instances" {
  for_each = { for idx, instance in var.instances : instance.name => instance }
  name     = each.value.name
  image    = each.value.image
  type     = try(each.value.type, local.default_type)
  config   = each.value.config
  profiles = try(concat(local.default_profiles, each.value.extra_profiles), local.default_profiles)
}
