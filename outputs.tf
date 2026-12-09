output "vsi_id" {
  description = "ID of the VSI."
  value       = ibm_is_instance.vsi.id
}

output "floating_ip" {
  description = "Public IP of the VSI."
  value       = ibm_is_floating_ip.fip.address
}

output "ssh_command" {
  description = "SSH command (save the private key first, see README)."
  value       = "ssh -i ${var.vsi_name}-key.pem ubuntu@${ibm_is_floating_ip.fip.address}"
}

output "private_key_pem" {
  description = "Generated private key. Retrieve with: terraform output -raw private_key_pem"
  value       = tls_private_key.ssh.private_key_openssh
  sensitive   = true
}
