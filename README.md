# demo-vm

Creates a lightweight Ubuntu VSI in IBM Cloud `us-east`, inside an existing resource group and VPC.

| Item | Value |
|---|---|
| Name | `demo-vm` |
| Profile | `bx2-4x16` (4 vCPU, 16 GB RAM) |
| Image | Ubuntu (`var.image_name`) |
| SSH key | Generated (RSA 4096), registered in IBM Cloud |
| Security group | Inbound TCP 22 from `var.ssh_ingress_cidr` (default `0.0.0.0/0`); outbound TCP 80 only |

Also created: a subnet in the existing VPC (needed to place the VSI) and a floating IP (for SSH from the internet).
The security group uses the `terraform-ibm-modules/security-group/ibm` module.

## Usage

```powershell
$env:IC_API_KEY = "<your IBM Cloud API key>"

# terraform.tfvars (git-ignored)
#   resource_group_name = "my-rg"
#   vpc_name            = "my-vpc"

terraform init
terraform plan
terraform apply

terraform output -raw private_key_pem > demo-vm-key.pem   # git-ignored
ssh -i demo-vm-key.pem ubuntu@$(terraform output -raw floating_ip)
```

## Notes

- The VPC must be in `us-east`. If it has no address prefix in `var.zone`, the subnet creation fails; pick a zone that has one.
- Verify the image name before applying: `ibmcloud is images --visibility public`.
- The private key is stored in Terraform state; protect the state.
- Outbound is limited to port 80, so DNS/HTTPS (e.g. `apt` over HTTPS) will not work.
