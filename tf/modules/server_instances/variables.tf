variable "instances" {
  type = set(object({
    name           = string,
    image          = string,
    type           = optional(string),
    config         = optional(map(string))
    extra_profiles = optional(list(string))
  }))
  description = "Instance parameters"
}

variable "endpoint_address" {
  type        = string
  description = "Address of incus cluster endpoint"
  default     = "192.168.40.11"
}

variable "endpoint_port" {
  type        = string
  description = "Port of incus cluster endpoint"
  default     = "8443"
}

variable "bucket_port" {
  type        = string
  description = "S3 compatible incus bucket port"
  default     = "8444"
}