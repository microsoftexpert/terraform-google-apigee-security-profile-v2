# ☁️ Google Cloud **Apigee Security Profile V2** Terraform Module

> Manages an org-scoped Advanced API Security profile — a weighted collection of assessment
> checks used to compute a security posture score. Targets `hashicorp/google ~> 7.0`.

![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.12.0-7B42BC?logo=terraform)
![Provider](https://img.shields.io/badge/google-~%3E7.0-4285F4?logo=googlecloud)
![Module Version](https://img.shields.io/badge/module-v1.0.0-1F6FEB)
![Module Type](https://img.shields.io/badge/type-standalone-8957E5)
![Resource Count](https://img.shields.io/badge/resources-1-2E7D32)
![Posture](https://img.shields.io/badge/posture-plan--only-174EA6)

---

## 🧩 Overview

- Provisions a single `google_apigee_security_profile_v2` — an org-level Advanced API Security
 profile combining any number of weighted assessment checks.
- `profile_assessment_configs` is a repeating nested block on this same resource (a provider-level
 `set`), not a separate child resource — rendered here via `dynamic`.
- `weight` is a confirmed closed enum (`MINOR`/`MODERATE`/`MAJOR`); `assessment` is a confirmed
 free-form identifier with no enumerated set in the provider schema.

> ⚠️ **Hard prerequisite:** Advanced API Security must be enabled on the target organization via
> `google_apigee_addons_config`'s `api_security_config.enabled = true` before this module can
> successfully apply — confirmed by the live upstream doc example's own explicit `depends_on`
> against that resource. This library does not yet have a dedicated addons-config module; the
> caller must manage that resource directly until one is added.

---

## ❤️ Support this project

If these Terraform modules have been helpful to you or your organization, I'd appreciate your support in any of the following ways:

- ⭐ **Star this repository** to help others discover this Terraform module.
- 🤝 **Connect with me on LinkedIn:** [linkedin.com/in/microsoftexpert](https://www.linkedin.com/in/microsoftexpert)
- ☕ **Buy me a coffee:** [buymeacoffee.com/microsoftexpert](https://buymeacoffee.com/microsoftexpert)

Whether it's a star, a professional connection, or a coffee, every gesture helps keep these modules actively maintained and continually improving. Thank you for being part of the community!

---

## 🗺️ Where this fits

```mermaid
flowchart LR
 ORG["terraform-google-apigee-organization<br/>(required)"]:::keystone
 ADDONS["google_apigee_addons_config<br/>(external prerequisite)"]:::sibling
 THIS["terraform-google-apigee-security-profile-v2<br/>(this module — standalone)"]:::thismodule
 COND["terraform-google-apigee-security-monitoring-condition<br/>(future batch)"]:::sibling

 ORG -.->|"id -> org_id"| THIS
 ADDONS -.->|"api_security_config.enabled=true (prerequisite)"| THIS
 THIS -.->|"name -> profile_id"| COND

 classDef thismodule fill:#4285F4,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
 classDef sibling fill:#E8EAED,color:#202124,stroke:#9AA0A6,stroke-width:1px;
```

---

## 🧬 What this builds

```mermaid
flowchart TB
 subgraph Inputs
 ORGID["var.org_id"]
 PID["var.profile_id"]
 DESC["var.description"]
 PAC["var.profile_assessment_configs"]
 end

 KEYSTONE["google_apigee_security_profile_v2.this"]:::keystone

 ORGID --> KEYSTONE
 PID --> KEYSTONE
 DESC --> KEYSTONE
 PAC -->|"dynamic block"| KEYSTONE

 KEYSTONE --> OUTID["id, name, create_time, update_time"]

 classDef keystone fill:#174EA6,color:#FFFFFF,stroke:#174EA6,stroke-width:1px;
```

**Resource inventory**: one resource, `google_apigee_security_profile_v2.this`.

---

## ✅ Provider / Versions

| Item | Value |
|---|---|
| Terraform | `>= 1.12.0` |
| `google` provider | `~> 7.0` |
| Provider block | None — the caller configures `google` |

**Schema notes that bite**:

- `org_id` is CONFIRMED via a live doc example to consume the organization's `.id` output.
- `assessment` values are free-form kebab-case identifiers with no enumerated set in the provider
 schema (confirmed via the live example's own three values); `weight` IS a confirmed closed enum.
- Advanced API Security must be enabled on the organization first — a hard `apply`-time
 dependency, not caught at `plan` time.
- No `labels` — confirmed absent.

---

## 🔑 Required IAM Roles

- `roles/apigee.admin` or a narrower Advanced API Security administration role — organization-level
 security profile configuration.

---

## ☁️ GCP Prerequisites

- `apigee.googleapis.com` enabled.
- An Apigee organization must already exist.
- Advanced API Security enabled on the organization via `google_apigee_addons_config`'s
 `api_security_config.enabled = true`.

---

## 📁 Module Structure

```
terraform-google-apigee-security-profile-v2/
├── providers.tf # required_providers + required_version
├── variables.tf # org_id, profile_id, description, profile_assessment_configs, deletion_policy, timeouts
├── main.tf # google_apigee_security_profile_v2.this
├── outputs.tf # id, name, create_time, update_time
├── README.md
├── SCOPE.md
└── examples/
 └── basic/
```

---

## ⚙️ Quick Start

```hcl
module "apigee_security_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  profile_id  = "my-profile"
  description = "Baseline API security posture profile"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MAJOR" },
    { assessment = "mediation-policies-check", weight = "MODERATE" },
    { assessment = "threat-policies-check", weight = "MINOR" },
  ]
}
```

> ℹ️ The caller configures the `google` provider block with valid ADC, Workload Identity
> Federation, or a service-account key per our authentication model.

---

## 🔌 Cross-Module Contract

**Consumes**

| Input | Type | Source module |
|---|---|---|
| `org_id` | `string` | `terraform-google-apigee-organization` (required, CONFIRMED `.id`) |

**Emits**

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform-internal id | None in this batch |
| `name` | Computed resource name (full path) | None in this batch |
| `profile_id` | Bare resource ID (pass-through of `var.profile_id`) | `terraform-google-apigee-security-monitoring-condition` (as `profile`) |
| `create_time` | Creation timestamp | None in this batch |
| `update_time` | Last-updated timestamp | None in this batch |

No `self_link`.

---

## 📚 Example Library

<details>
<summary><strong>1 · Matches the upstream doc example exactly</strong></summary>

```hcl
module "apigee_security_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  profile_id  = "my-profile"
  description = "terraform test description"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MAJOR" },
    { assessment = "mediation-policies-check", weight = "MODERATE" },
    { assessment = "threat-policies-check", weight = "MINOR" },
  ]
}
```
</details>

<details>
<summary><strong>2 · Single assessment, minimal profile</strong></summary>

```hcl
module "apigee_security_profile_minimal" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id     = module.apigee_org.id
  profile_id = "auth-only-profile"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MAJOR" },
  ]
}
```
</details>

<details>
<summary><strong>3 · Without a description</strong></summary>

```hcl
module "apigee_security_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id     = module.apigee_org.id
  profile_id = "my-profile"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MAJOR" },
  ]
}
```
</details>

<details>
<summary><strong>4 · All-MAJOR weighting for a critical environment</strong></summary>

```hcl
module "apigee_security_profile_critical" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id      = module.apigee_org.id
  profile_id  = "prod-critical-profile"
  description = "Strict posture scoring for production-critical proxies"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MAJOR" },
    { assessment = "mediation-policies-check", weight = "MAJOR" },
    { assessment = "threat-policies-check", weight = "MAJOR" },
  ]
}
```
</details>

<details>
<summary><strong>5 · Custom deletion_policy (ABANDON for a throwaway test profile)</strong></summary>

```hcl
module "apigee_security_profile_scratch" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id          = module.apigee_org.id
  profile_id      = "scratch-profile"
  deletion_policy = "ABANDON"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MINOR" },
  ]
}
```
</details>

<details>
<summary><strong>6 · Custom timeouts</strong></summary>

```hcl
module "apigee_security_profile" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id     = module.apigee_org.id
  profile_id = "my-profile"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MAJOR" },
  ]

  timeouts = {
    create = "5m"
    update = "5m"
    delete = "5m"
  }
}
```
</details>

<details>
<summary><strong>7 · Two profiles — one lenient for dev, one strict for prod</strong></summary>

```hcl
module "apigee_security_profile_dev" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id     = module.apigee_org.id
  profile_id = "dev-profile"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MINOR" },
  ]
}

module "apigee_security_profile_prod" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-security-profile-v2.git?ref=v1.0.0"

  org_id     = module.apigee_org.id
  profile_id = "prod-profile"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MAJOR" },
    { assessment = "mediation-policies-check", weight = "MAJOR" },
    { assessment = "threat-policies-check", weight = "MAJOR" },
  ]
}
```
> ℹ️ Each profile is its own singleton — one module instance per profile id, never a `for_each`
> inside a single instance, since `google_apigee_security_profile_v2` has no natural child
> collection beyond its own nested `profile_assessment_configs`.
</details>

<details>
<summary><strong>8 · Reading computed metadata back</strong></summary>

```hcl
output "profile_name" {
  value = module.apigee_security_profile.name
}

output "profile_update_time" {
  value = module.apigee_security_profile.update_time
}
```
</details>

<details>
<summary><strong>9 · 🏗️ End-to-end composition</strong></summary>

```hcl
module "apigee_org" {
  source = "git::https://github.com/microsoftexpert/terraform-google-apigee-organization.git?ref=v1.0.0"

  project_id          = "casey-prod-apigee"
  analytics_region    = "us-central1"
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

  org_id      = module.apigee_org.id
  profile_id  = "my-profile"
  description = "Baseline API security posture profile"

  profile_assessment_configs = [
    { assessment = "auth-policies-check", weight = "MAJOR" },
    { assessment = "mediation-policies-check", weight = "MODERATE" },
    { assessment = "threat-policies-check", weight = "MINOR" },
  ]

  depends_on = [google_apigee_addons_config.security_addons]
}
```
</details>

---

## 📥 Inputs

| Group | Variables |
|---|---|
| Identity | `org_id`, `profile_id` |
| Configuration | `description`, `profile_assessment_configs` |
| Lifecycle | `deletion_policy`, `timeouts` |

<details>
<summary>Full <code>object</code> schemas</summary>

```hcl
variable "org_id" {
  type = string
}

variable "profile_id" {
  type = string
}

variable "description" {
  type    = string
  default = null
}

variable "profile_assessment_configs" {
  type = list(object({
    assessment = string
    weight     = string
  }))
}

variable "deletion_policy" {
  type    = string
  default = "PREVENT"
}

variable "timeouts" {
  type = object({
    create = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default = null
}
```
</details>

---

## 🧾 Outputs

| Output | Description |
|---|---|
| `id` | Terraform-internal id of the security profile |
| `name` | Computed resource name (full path) |
| `profile_id` | Bare resource ID (pass-through of `var.profile_id`) |
| `create_time` | Creation timestamp |
| `update_time` | Last-updated timestamp |

No `self_link` output.

---

## 🧠 Architecture Notes

- `org_id` is CONFIRMED `.id` via a live doc example.
- `weight` is enforced via `validation {}` as a closed enum; `assessment` is deliberately
 unconstrained since the provider does not document a closed set.
- Advanced API Security must be enabled on the organization before this module's `apply`
 succeeds — a hard runtime dependency this module cannot detect at `plan` time.

---

## 🧱 Design Principles

| Concern | Secure default | Opt-out (explicit) |
|---|---|---|
| Profile deletion | `deletion_policy = "PREVENT"` | Caller sets `"DELETE"` or `"ABANDON"` explicitly |
| Assessment weight validity | `weight` restricted to `MINOR`/`MODERATE`/`MAJOR` at plan time | N/A — always enforced |

---

## 🚀 Runbook

```bash
terraform init -backend=false
terraform validate
terraform fmt -check
```

Pin `?ref=v1.0.0` — never a branch. This library is plan-only; a human applies from CI with valid
credentials.

---

## 🧪 Testing

`validate`/`fmt -check` confirm structural and syntactic correctness only, including that
`weight` is one of the three accepted literals and `profile_assessment_configs` is non-empty. They
do NOT confirm Advanced API Security is enabled on the target organization, nor that `assessment`
values correspond to real Apigee assessment types — a typo'd `assessment` value surfaces only at
`apply` time against a real project.

---

## 💬 Example Output

```
id = "organizations/casey-prod-apigee/securityProfilesV2/my-profile"
name = "organizations/casey-prod-apigee/securityProfilesV2/my-profile"
create_time = "2026-01-15T10:00:00Z"
update_time = "2026-01-15T10:00:00Z"
```

---

## 🔍 Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `apply` fails with an API error about Advanced API Security | The organization does not have Advanced API Security enabled | Enable `google_apigee_addons_config`'s `api_security_config.enabled = true` first |
| `plan` rejects `profile_assessment_configs` | Empty list, or a `weight` outside the three accepted literals | Add at least one entry with a valid `weight` |
| Assessment name typo silently produces no data | `assessment` values are not validated against a closed set | Double-check the assessment identifier against Apigee's own security profile documentation |

---

## 🔗 Related Docs

- [`google_apigee_security_profile_v2` resource docs](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/apigee_security_profile_v2)
- `terraform-google-apigee-organization` — required parent module
- This module's [`SCOPE.md`](./SCOPE.md)
