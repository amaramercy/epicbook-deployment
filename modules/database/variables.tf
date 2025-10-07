variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "mysql_sku" {
  type = string
}

variable "mysql_admin_password" {
  type      = string
  sensitive = true
}

variable "private_subnet_id" {
  type = string
}

variable "vnet_id" {
  type = string
}
