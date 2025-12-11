# Specify the libvirt provider
# https://registry.terraform.io/providers/dmacvicar/libvirt/latest/docs 
# https://github.com/dmacvicar/terraform-provider-libvirt
terraform {
	required_providers {
		libvirt = {
			source = "dmacvicar/libvirt"
		}
	}
}
provider "libvirt" {
	uri = "qemu:///system"
}

locals {
	hostname		= var.hostname
	disk_size		= var.disk_size
	vcpu			= var.vcpu
	memory			= var.memory
	nic_list		= var.nic_list
}

# create a new blank disk
resource "libvirt_volume" "primary" {
	name    = local.hostname
	size    = local.disk_size
	pool    = "default"
	format  = "qcow2"
}

# create a new blank domain - boot from iso URL
resource "libvirt_domain" "vm" {
	name	= local.hostname
	cpu {
		mode = "host-passthrough"
	}
	vcpu	= local.vcpu
	memory	= local.memory
	console {
		type        = "pty"
		target_port = "0"
		target_type = "serial"
	}
	autostart = true
	boot_device {
		dev = [ "hd", "cdrom" ]
	}

	# disks
	disk {
		volume_id	= libvirt_volume.primary.id
		scsi		= "true"
	}
	disk {
		url		= "http://pxe.apnex.io/rocky-97-sda.iso"
	}

	# primary nic
	network_interface {
		network_name	= "default"
		wait_for_lease	= true
	}
	
	# additional nics
	dynamic "network_interface" {
		for_each = local.nic_list
		content {
			network_name = network_interface.value.network_name
		}
	}
}

# outputs
output "hostname" {
	value = local.hostname
}
output "address" {
	value = libvirt_domain.vm.network_interface.0.addresses.0
}
