terraform {
  required_version = ">= 1.6.0"

  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "~> 0.6"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
    }
  }
}

provider "kind" {}

provider "helm" {
  kubernetes {
    host                   = kind_cluster.obs_lab.endpoint
    client_certificate     = kind_cluster.obs_lab.client_certificate
    client_key             = kind_cluster.obs_lab.client_key
    cluster_ca_certificate = kind_cluster.obs_lab.cluster_ca_certificate
  }
}

provider "kubernetes" {
  host                   = kind_cluster.obs_lab.endpoint
  client_certificate     = kind_cluster.obs_lab.client_certificate
  client_key             = kind_cluster.obs_lab.client_key
  cluster_ca_certificate = kind_cluster.obs_lab.cluster_ca_certificate
}
