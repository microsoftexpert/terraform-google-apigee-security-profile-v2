# main.tf — terraform-google-apigee-security-profile-v2
#
# Standalone module: `google_apigee_security_profile_v2.this`. `org_id` consumes the
# organization's own `.id` output — CONFIRMED via a live doc example.

resource "google_apigee_security_profile_v2" "this" {
 org_id = var.org_id
 profile_id = var.profile_id
 description = var.description

 dynamic "profile_assessment_configs" {
 for_each = var.profile_assessment_configs
 content {
 assessment = profile_assessment_configs.value.assessment
 weight = profile_assessment_configs.value.weight
 }
 }

 deletion_policy = var.deletion_policy

 dynamic "timeouts" {
 for_each = var.timeouts != null ? [var.timeouts]: []
 content {
 create = try(timeouts.value.create, null)
 update = try(timeouts.value.update, null)
 delete = try(timeouts.value.delete, null)
 }
 }
}
