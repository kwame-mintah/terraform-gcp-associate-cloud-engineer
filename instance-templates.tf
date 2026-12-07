# Instance Templates ----------------------------
# -----------------------------------------------
# We need more templates in the world, no more dilly-dallying

resource "google_compute_region_instance_template" "generic_instance_template" {
  name        = "generic-instance-template-${local.org_suffix}"
  description = "This template is used to create app server instances."
  project     = google_project.project.project_id

  tags = ["http-server", "https-server"]

  labels = {
    environment = var.environment
  }

  instance_description = "A generic instance created on the an ec2-standard machine type"
  machine_type         = "e2-standard-2"
  can_ip_forward       = false

  scheduling {
    automatic_restart   = true
    on_host_maintenance = "MIGRATE"
  }

  disk {
    source_image      = data.google_compute_image.debian.self_link
    auto_delete       = true
    boot              = true
    resource_policies = [google_compute_resource_policy.generic_template_back_up_disk_policy.id]
  }

  network_interface {
    subnetwork = google_compute_subnetwork.generic_instance_template_subnetwork.self_link
  }

  service_account {
    email  = google_service_account.generic_instance_template_service_account.email
    scopes = ["cloud-platform"]
  }

  metadata = {
    # Enable VM Manager - osconfig-agent (Patch, OS Policies, OS Inventory)
    enable-osconfig = "TRUE"
  }

  depends_on = [
    google_service_account.generic_instance_template_service_account,
    google_compute_resource_policy.generic_template_back_up_disk_policy,
    google_compute_network.generic_instance_template_vpc,
    google_compute_subnetwork.generic_instance_template_subnetwork
  ]
}

resource "google_compute_resource_policy" "generic_template_back_up_disk_policy" {
  name    = "every-day-4am"
  region  = var.gcp_region
  project = google_project.project.project_id
  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = "04:00"
      }
    }
  }
}

data "google_compute_image" "debian" {
  family  = "debian-13"
  project = "debian-cloud"
}
