# variables.tf — terraform-google-apigee-security-profile-v2
#
# Standalone module: `google_apigee_security_profile_v2.this`. An org-scoped Advanced API Security
# profile — a weighted collection of assessment checks (auth policy coverage, mediation policy
# coverage, threat protection coverage, etc.) used to compute a security posture score for
# environments monitored under this profile.
#
# CONFIRMED via a live executable doc example: `org_id` is populated from
# `google_apigee_organization.apigee_org.id` — consumes the organization's `.id` output. This
# resource's own `org_id` description explicitly states the `organizations/{{org_name}}` format,
# the same wording pattern already confirmed `.id` elsewhere in this batch.
#
# CONFIRMED via the same live example: `assessment` values are free-form kebab-case identifiers
# (e.g. `"auth-policies-check"`, `"mediation-policies-check"`, `"threat-policies-check"`) — the
# provider schema and docs do NOT enumerate a closed set, so this module does not constrain
# `assessment` via `validation {}` (unlike `weight`, which IS a confirmed closed enum).
#
# NO `labels` VARIABLE — confirmed absent from this resource's own live schema.

variable "org_id" {
 description = <<-EOT
 Apigee organization this security profile belongs to, in the format
 `organizations/{{org_name}}` (`google_apigee_security_profile_v2.this.org_id`). Required.

 CONFIRMED via a live doc example to consume the organization's `.id` output. Sourceable from
 `terraform-google-apigee-organization`'s own `id` output.

 Prerequisite: the target organization must have Advanced API Security enabled via
 `google_apigee_addons_config.addons_config.api_security_config.enabled = true`
 (`terraform-google-apigee-control-plane-access` does not cover this — Advanced API Security is
 enabled through the addons config resource, not yet modeled in this library) before a
 security profile can be created against it.
 EOT
 type = string

 validation {
 condition = can(regex("^organizations/[^/]+$", var.org_id))
 error_message = "org_id: must be in the format organizations/{org_name}."
 }
}

variable "profile_id" {
 description = <<-EOT
 Resource ID of the security profile (`google_apigee_security_profile_v2.this.profile_id`).
 Required. This is a force-new field.
 EOT
 type = string
}

variable "description" {
 description = <<-EOT
 Description of the security profile (`google_apigee_security_profile_v2.this.description`).
 Optional, default `null`.
 EOT
 type = string
 default = null
}

variable "profile_assessment_configs" {
 description = <<-EOT
 List of assessment configurations for this profile
 (`google_apigee_security_profile_v2.this.profile_assessment_configs`). Required, at least one
 entry (the provider schema enforces `min_items = 1` on this nested block, modeled here via a
 `list` rendered through `dynamic`).

 Each entry:
 ```
 {
 assessment = string # required — free-form kebab-case identifier, e.g. "auth-policies-check";
 # CONFIRMED the provider does not enumerate a closed set, so this module
 # does not validate this field's value
 weight = string # required — one of "MINOR", "MODERATE", "MAJOR"
 }
 ```
 EOT
 type = list(object({
 assessment = string
 weight = string
 }))

 validation {
 condition = length(var.profile_assessment_configs) > 0
 error_message = "profile_assessment_configs: must contain at least one entry."
 }

 validation {
 condition = alltrue([
 for c in var.profile_assessment_configs: contains(["MINOR", "MODERATE", "MAJOR"], c.weight)
 ])
 error_message = "profile_assessment_configs: each entry's weight must be one of \"MINOR\", \"MODERATE\", or \"MAJOR\"."
 }
}

variable "deletion_policy" {
 description = <<-EOT
 Whether Terraform is prevented from destroying this security profile
 (`google_apigee_security_profile_v2.this.deletion_policy`). One of `"DELETE"`, `"ABANDON"`, or
 `"PREVENT"`.

 Defaults to `"PREVENT"` — a house extension over the provider's own native `"DELETE"` default.
 EOT
 type = string
 default = "PREVENT"

 validation {
 condition = contains(["DELETE", "ABANDON", "PREVENT"], var.deletion_policy)
 error_message = "deletion_policy: must be one of \"DELETE\", \"ABANDON\", or \"PREVENT\"."
 }
}

variable "timeouts" {
 description = <<-EOT
 Optional create/update/delete timeouts for `google_apigee_security_profile_v2.this`.
 EOT
 type = object({
 create = optional(string)
 update = optional(string)
 delete = optional(string)
 })
 default = null
}
