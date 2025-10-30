## SYN

### main.tf
```
locals {
	hostname	= "rocky-01"
	disk_size	= 20000000000 # 20GB
	vcpu		= 2
	memory		= 2048
	nic_list	= [ # optional additional nics (beyond primary nic)
		{
			network_name = "net2"
		},
		{
			network_name = "net3"
		},
		{
			network_name = "net4"
		}
	]
}

module "rocky-01" {
	source		= "github.com/apnex/mod-kvm-rocky"
	hostname	= local.hostname
	disk_size	= local.disk_size
	vcpu		= local.vcpu
	memory		= local.memory
	nic_list	= local.nic_list
}

output "vm_address" {
	value = module.rocky-01.address
}
output "vm_hostname" {
	value = module.rocky-01.hostname
}
```

### apply
```
terraform init
terraform plan
terraform apply -auto-approve
```
