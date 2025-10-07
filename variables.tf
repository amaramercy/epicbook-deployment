variable "environment" {
  description = "Environment name (managed by workspace)"
  type        = string
  default     = "dev"
}

variable "mysql_admin_password" {
  description = "MySQL administrator password"
  type        = string
  sensitive   = true
}

locals {
  config = {
    dev = {
      location       = "australiaeast"
      vm_size        = "Standard_B1s"
      mysql_sku      = "B_Standard_B1ms"
      vnet_cidr      = "10.0.0.0/16"
      public_subnet  = "10.0.1.0/24"
      private_subnet = "10.0.2.0/24"
    }
    prod = {
      location       = "australiaeast"
      vm_size        = "Standard_B2s"
      mysql_sku      = "GP_Standard_D2ds_v4"
      vnet_cidr      = "10.1.0.0/16"
      public_subnet  = "10.1.1.0/24"
      private_subnet = "10.1.2.0/24"
    }
  }

  env = local.config[terraform.workspace]
}
