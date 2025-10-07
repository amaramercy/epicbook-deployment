resource "azurerm_public_ip" "main" {
  name                = "${var.environment}-amah-vm-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "main" {
  name                = "${var.environment}-amah-vm-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.main.id
  }
}

data "template_file" "cloud_init" {
  template = file("${path.module}/cloud-init.yaml")

  vars = {
    mysql_fqdn           = var.mysql_fqdn
    mysql_admin_user     = var.mysql_admin_user
    mysql_admin_password = var.mysql_admin_password
    database_name        = var.database_name
  }
}

resource "azurerm_linux_virtual_machine" "main" {
  name                = "${var.environment}-amah-vm"
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size
  admin_username      = "azureuser"

  network_interface_ids = [
    azurerm_network_interface.main.id
  ]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("~/.ssh/id_rsa.pub")
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  custom_data = base64encode(data.template_file.cloud_init.rendered)
}
