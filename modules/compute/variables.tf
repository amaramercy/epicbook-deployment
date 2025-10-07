variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "vm_size" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "mysql_fqdn" {
  type = string
}

variable "mysql_admin_user" {
  type = string
}

variable "mysql_admin_password" {
  type      = string
  sensitive = true
}

variable "database_name" {
  type = string
}
