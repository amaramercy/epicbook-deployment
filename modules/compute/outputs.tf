output "vm_public_ip" {
  description = "Public IP address of the application VM"
  value       = azurerm_public_ip.main.ip_address
}

output "vm_id" {
  description = "ID of the application VM"
  value       = azurerm_linux_virtual_machine.main.id
}
