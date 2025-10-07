resource "azurerm_private_dns_zone" "mysql" {
  name                = "${var.environment}-amah.private.mysql.database.azure.com"
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "mysql" {
  name                  = "${var.environment}-mysql-vnet-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.mysql.name
  virtual_network_id    = var.vnet_id
  depends_on = [azurerm_private_dns_zone.mysql]
}

resource "azurerm_mysql_flexible_server" "main" {
  name                   = "${var.environment}-amah-mysql-server"
  resource_group_name    = var.resource_group_name
  location               = var.location
  administrator_login    = "amahadmin"
  administrator_password = var.mysql_admin_password
  sku_name               = var.mysql_sku
  delegated_subnet_id    = var.private_subnet_id
  private_dns_zone_id    = azurerm_private_dns_zone.mysql.id
  depends_on = [azurerm_private_dns_zone_virtual_network_link.mysql]

  storage {
    size_gb = 20
  }
  backup_retention_days = 7
}

resource "azurerm_mysql_flexible_database" "main" {
  name                = "epicbookdb"
  resource_group_name = var.resource_group_name
  server_name         = azurerm_mysql_flexible_server.main.name
  charset             = "utf8mb4"
  collation           = "utf8mb4_unicode_ci"
}
