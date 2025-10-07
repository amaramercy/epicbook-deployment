output "vm_public_ip" {
  description = "Public IP address of the application VM"
  value       = module.compute.vm_public_ip
}

output "mysql_fqdn" {
  description = "FQDN of the MySQL server"
  value       = module.database.mysql_fqdn
}

output "application_url" {
  description = "URL to access the application"
  value       = "http://${module.compute.vm_public_ip}/gallery"
}
