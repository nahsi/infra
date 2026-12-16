terraform {
  cloud {
    organization = "nahsilabs"

    workspaces {
      name = "talos"
    }
  }

  required_providers {
    adguard = {
      source  = "gmichels/adguard"
      version = "~> 1"
    }
    talos = {
      source  = "siderolabs/talos"
      version = "~> 0.12.0"
    }
    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "~> 1.16"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.7"
    }
  }
}

provider "adguard" {
  host     = "adguard.nahsi.dev"
  username = var.adguard_username
  password = var.adguard_password
  scheme   = "https"
}

variable "adguard_username" {
  type = string
}

variable "adguard_password" {
  type      = string
  sensitive = true
}
