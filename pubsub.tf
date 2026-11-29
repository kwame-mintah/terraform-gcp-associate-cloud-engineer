# Pub/Sub ---------------------------------------
# -----------------------------------------------
# Please like and subscribe, see you on the next one.

resource "google_pubsub_topic" "use_case_topic" {
  name    = "gcp-ace-${var.environment}-topic-${local.org_suffix}"
  project = google_project.project.project_id
}

resource "google_pubsub_topic" "use_case_topic_dead_letter" {
  name    = "gcp-ace-${var.environment}-topic-${local.org_suffix}-dlq"
  project = google_project.project.project_id
}

resource "google_tags_tag_binding" "use_case_topic_tag_binding" {
  parent     = "//pubsub.googleapis.com/projects/${google_project.project.number}/topics/${google_pubsub_topic.use_case_topic.name}"
  tag_value  = google_tags_tag_value.project_env_tag_value.id
  depends_on = [google_pubsub_topic.use_case_topic]
}

resource "google_pubsub_subscription" "use_case_subscription" {
  name    = "gcp-ace-${var.environment}-sub-${local.org_suffix}"
  project = google_project.project.project_id
  topic   = google_pubsub_topic.use_case_topic.id

  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.use_case_topic_dead_letter.id
    max_delivery_attempts = 10
  }
}
