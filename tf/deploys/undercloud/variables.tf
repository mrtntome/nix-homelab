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

variable "rootfs_size" {
  type        = number
  description = "Default size for rootfs (ie. /) in GigaBytes"
  default     = 30
}