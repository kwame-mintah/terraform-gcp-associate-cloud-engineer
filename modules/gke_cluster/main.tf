# Minimal Autopilot GKE Cluster
#trivy:ignore:GCP-0061
resource "google_container_cluster" "gke" {
  name             = var.gke_cluster_name
  location         = var.gcp_region
  project          = var.gcp_project
  enable_autopilot = true
  binary_authorization {
    evaluation_mode = "PROJECT_SINGLETON_POLICY_ENFORCE"
  }

  network    = var.gke_cluster_vpc_network
  subnetwork = var.gke_cluster_subnetwork

  resource_labels = var.labels

  ip_allocation_policy {}

  cluster_autoscaling {
    auto_provisioning_defaults {
      service_account = var.gke_cluster_service_account_email_address
    }
  }

  private_cluster_config {
    enable_private_nodes = true
  }

  # enable_intranode_visibility = true (conflicts with enable_autopilot configuration above)

  # Autopilot clusters are not eligible for the extended channel.
  # release_channel {
  #   channel = "EXTENDED"
  # }

  # Set `deletion_protection` to `true` will ensure that one cannot
  # accidentally delete this instance by use of Terraform.
  deletion_protection = false
}
