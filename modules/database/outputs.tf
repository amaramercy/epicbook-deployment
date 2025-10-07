output "mysql_fqdn" { value = azurerm_mysql_flexible_server.main.fqdn }
output "mysql_admin_user" { value = azurerm_mysql_flexible_server.main.administrator_login }
output "database_name" { value = azurerm_mysql_flexible_database.main.name }