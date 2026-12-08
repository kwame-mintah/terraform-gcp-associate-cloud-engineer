# Google Kubernetes Engine ----------------------
# -----------------------------------------------
# No comment can be provided ast this time

module "gke_cluster" {
  source                                    = "./modules/gke_cluster"
  gcp_region                                = var.gcp_region
  gcp_project                               = google_project.project.project_id
  gke_cluster_name                          = "gke-gcp-ace-${local.org_suffix}"
  gke_cluster_subnetwork                    = google_compute_subnetwork.generic_instance_template_subnetwork.name
  gke_cluster_vpc_network                   = google_compute_network.generic_instance_template_vpc.name
  gke_cluster_service_account_email_address = google_service_account.gke_cluster_service_account.email
  labels                                    = var.gcp_default_labels
}
