terraform {
 required_version = ">= 1.12.0"
 required_providers {
 google = {
 source = "hashicorp/google"
 version = "~> 7.0"
 }
 }
}

provider "google" {}

module "apigee_org" {
 source = "git::https://github.com/microsoftexpert/terraform-google-apigee-organization.git?ref=v1.0.0"

 project_id = "casey-prod-apigee"
 analytics_region = "us-central1"
 disable_vpc_peering = true
}

resource "google_apigee_addons_config" "security_addons" {
 org = module.apigee_org.name
 addons_config {
 api_security_config {
 enabled = true
 }
 }
}

module "apigee_security_profile" {
 source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

 org_id = module.apigee_org.id
 profile_id = "my-profile"
 description = "Baseline API security posture profile"

 profile_assessment_configs = [
 { assessment = "auth-policies-check", weight = "MAJOR" },
 { assessment = "mediation-policies-check", weight = "MODERATE" },
 { assessment = "threat-policies-check", weight = "MINOR" },
 ]

 depends_on = [google_apigee_addons_config.security_addons]
}

output "security_profile_id" {
 value = module.apigee_security_profile.id
}
