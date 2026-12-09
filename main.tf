locals {
  # IBM Cloud user tags are strings; key/value is expressed as "key:value"
  tags = ["dept:${var.dept}"]
}

############################
# Existing resources
############################
data "ibm_resource_group" "rg" {
  name = var.resource_group_name
}

data "ibm_is_vpc" "vpc" {
  name = var.vpc_name
}

data "ibm_is_image" "ubuntu" {
  name = var.image_name
}

############################
# Subnet in the existing VPC
############################
resource "ibm_is_subnet" "subnet" {
  name                     = "${var.vsi_name}-subnet"
  vpc                      = data.ibm_is_vpc.vpc.id
  zone                     = var.zone
  total_ipv4_address_count = 16
  resource_group           = data.ibm_resource_group.rg.id
  tags                     = local.tags
}

############################
# SSH key
############################
resource "tls_private_key" "ssh" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "ibm_is_ssh_key" "key" {
  name           = "${var.vsi_name}-key"
  public_key     = tls_private_key.ssh.public_key_openssh
  resource_group = data.ibm_resource_group.rg.id
  tags           = local.tags
}

############################
# Security group
#   inbound  : TCP 22 from var.ssh_ingress_cidr
#   outbound : TCP 80 to anywhere
############################
module "security_group" {
  source  = "terraform-ibm-modules/security-group/ibm"
  version = "2.11.0"

  security_group_name = "${var.vsi_name}-sg"
  vpc_id              = data.ibm_is_vpc.vpc.id
  resource_group      = data.ibm_resource_group.rg.id
  resource_tags       = local.tags

  security_group_rules = [
    {
      name      = "allow-ssh-inbound"
      direction = "inbound"
      remote    = var.ssh_ingress_cidr
      protocol  = "tcp"
      port_min  = 22
      port_max  = 22
    },
    {
      name      = "allow-http-outbound"
      direction = "outbound"
      remote    = "0.0.0.0/0"
      protocol  = "tcp"
      port_min  = 80
      port_max  = 80
    }
  ]
}

############################
# Virtual server instance
############################
resource "ibm_is_instance" "vsi" {
  name           = var.vsi_name
  vpc            = data.ibm_is_vpc.vpc.id
  zone           = var.zone
  profile        = var.profile
  image          = data.ibm_is_image.ubuntu.id
  keys           = [ibm_is_ssh_key.key.id]
  resource_group = data.ibm_resource_group.rg.id
  tags           = local.tags

  primary_network_interface {
    subnet          = ibm_is_subnet.subnet.id
    security_groups = [module.security_group.security_group_id]
  }

  boot_volume {
    name = "${var.vsi_name}-boot"
  }
}

# Public IP so SSH is reachable from the internet
resource "ibm_is_floating_ip" "fip" {
  name           = "${var.vsi_name}-fip"
  target         = ibm_is_instance.vsi.primary_network_interface[0].id
  resource_group = data.ibm_resource_group.rg.id
  tags           = local.tags
}
