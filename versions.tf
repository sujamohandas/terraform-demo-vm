terraform {
  required_version = ">= 1.5.0"

  cloud {
    organization = "eelab-automation"

    workspaces {
      name = "ibm-vsi-workshop-demo-bob"
    }
  }

  required_providers {
    ibm = {
      source  = "IBM-Cloud/ibm"
      version = ">= 2.1.0, < 3.0.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = ">= 4.0.0, < 5.0.0"
    }
  }
}

# The API key comes from the sensitive workspace variable "ibmcloud_api_key";
# never put it in code or tfvars.
provider "ibm" {
  ibmcloud_api_key = var.ibmcloud_api_key
  region           = var.region
}
