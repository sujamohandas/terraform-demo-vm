variable "ibmcloud_api_key" {
  description = "IBM Cloud API key. Set as a sensitive variable in the HCP Terraform workspace."
  type        = string
  sensitive   = true
}

variable "dept" {
  description = "Department value for the mandatory 'dept' tag (applied as 'dept:<value>')."
  type        = string

  validation {
    condition     = length(trimspace(var.dept)) > 0
    error_message = "dept must not be empty."
  }
}

variable "region" {
  description = "IBM Cloud region."
  type        = string
  default     = "us-east"
}

variable "zone" {
  description = "Zone for the subnet and VSI. Must belong to var.region."
  type        = string
  default     = "us-east-1"
}

variable "resource_group_name" {
  description = "Name of the existing resource group."
  type        = string
}

variable "vpc_name" {
  description = "Name of the existing VPC (must be in var.region)."
  type        = string
}

variable "vsi_name" {
  description = "Name of the virtual server instance."
  type        = string
  default     = "demo-vm"
}

variable "profile" {
  description = "Instance profile. bx2-4x16 = 4 vCPU, 16 GB RAM (org policy requires at least 16 GB)."
  type        = string
  default     = "bx2-4x16"
}

variable "image_name" {
  description = "Public Ubuntu image name. List options with: ibmcloud is images --visibility public | grep ubuntu"
  type        = string
  default     = "ibm-ubuntu-24-04-3-minimal-amd64-1"
}

variable "ssh_ingress_cidr" {
  description = "CIDR allowed to reach SSH (22). Defaults to anywhere as requested; restrict to your own IP/range where possible."
  type        = string
  default     = "0.0.0.0/0"
}
