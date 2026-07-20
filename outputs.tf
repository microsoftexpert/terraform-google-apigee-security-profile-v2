# No `self_link` output and no labels-related output: confirmed absent from this resource.

output "id" {
 description = "Terraform-internal id of the security profile."
 value = google_apigee_security_profile_v2.this.id
}

output "name" {
 description = "Computed resource name, format organizations/{{org_name}}/securityProfilesV2/{{profile_id}}."
 value = google_apigee_security_profile_v2.this.name
}

output "profile_id" {
 description = "Bare resource ID of the security profile (pass-through of var.profile_id). CONFIRMED via a live doc example on google_apigee_security_monitoring_condition that its `profile` argument consumes this bare id (e.g. \"google-default\"), NOT the full organizations/{{org}}/securityProfilesV2/{{profile_id}} path returned by `name`. Consumed by terraform-google-apigee-security-monitoring-condition as `profile`."
 value = google_apigee_security_profile_v2.this.profile_id
}

output "create_time" {
 description = "Timestamp at which this profile was created."
 value = google_apigee_security_profile_v2.this.create_time
}

output "update_time" {
 description = "Timestamp at which this profile was most recently updated."
 value = google_apigee_security_profile_v2.this.update_time
}
