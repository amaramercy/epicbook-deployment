resource "azurerm_resource_group" "main" {
  name     = "${terraform.workspace}-amah-rg"
  location = local.env.location
}

module "network" {
  source = "./modules/network"

  environment         = terraform.workspace
  location            = local.env.location
  resource_group_name = azurerm_resource_group.main.name
  vnet_cidr           = local.env.vnet_cidr
  public_subnet_cidr  = local.env.public_subnet
  private_subnet_cidr = local.env.private_subnet
}

module "database" {
  source = "./modules/database"

  environment          = terraform.workspace
  location             = local.env.location
  resource_group_name  = azurerm_resource_group.main.name
  mysql_sku            = local.env.mysql_sku
  mysql_admin_password = var.mysql_admin_password
  private_subnet_id    = module.network.private_subnet_id
  vnet_id              = module.network.vnet_id

  depends_on = [module.network]
}

module "compute" {
  source = "./modules/compute"

  environment          = terraform.workspace
  location             = local.env.location
  resource_group_name  = azurerm_resource_group.main.name
  vm_size              = local.env.vm_size
  subnet_id            = module.network.public_subnet_id
  mysql_fqdn           = module.database.mysql_fqdn
  mysql_admin_user     = module.database.mysql_admin_user
  mysql_admin_password = var.mysql_admin_password
  database_name        = module.database.database_name

  depends_on = [module.database]
}
