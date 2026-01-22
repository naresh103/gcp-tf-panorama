# main.tf
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.54"
    }
  }
}

provider "google" {
  project = "your-gcp-project-id"
  region  = "us-central1"  # or your preferred region
}

module "panorama" {
  source  = "PaloAltoNetworks/swfw-modules/google//modules/panorama"
  version = "~> 0.5"  # check latest version on registry.terraform.io

  region = "us-central1"
  panorama_version = "11.1.3"  # or latest supported, e.g., 11.2.x — check public images in GCP Marketplace for exact names
  panorama_sku     = "byol"    # or "bundle1"/"bundle2" if using PAYG, but BYOL is common

  name_prefix = "panorama-prod-"

  machine_type = "n2-standard-8"  # adjust based on sizing guide (e.g., 8-16 vCPU for medium/large scale)
  zone         = "us-central1-a"

  # Networking
  create_vpc       = true
  vpc_name         = "panorama-vpc"
  subnet_name_mgmt = "panorama-mgmt-subnet"
  mgmt_cidr        = "10.255.0.0/24"

  # Disks for logging (add more for >2TB total)
  logging_disks = {
    disk1 = { size = 2048 }  # 2 TB disk
    # disk2 = { size = 2048 }
  }

  # Optional: Bootstrap via metadata (simple) or GCS (full)
  init_cfg = {
    type             = "dhcp-client"
    ip_address       = ""  # leave empty for DHCP
    default_gateway  = ""
    netmask          = ""
    panorama_server  = ""  # if this Panorama needs to connect to another Panorama for HA
    vm_auth_key      = ""  # for auto-registration if managing firewalls
    authcodes        = "your-license-auth-code-here"  # optional
  }

  # Or use full bootstrap GCS bucket
  # bootstrap_bucket_name = "your-panorama-bootstrap-bucket"

  ssh_keys = "admin:ssh-rsa AAAAB3NzaC1yc2E... your-public-key-here"

  labels = {
    environment = "production"
  }
}
