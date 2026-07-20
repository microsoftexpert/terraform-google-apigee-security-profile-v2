# SCOPE.md — terraform-google-apigee-security-profile-v2

## Design intent

A standalone module managing an org-scoped Advanced API Security profile
(`google_apigee_security_profile_v2.this`) — a weighted collection of assessment checks used to
compute a security posture score for environments monitored under this profile.

## In scope

- `google_apigee_security_profile_v2.this` (keystone, standalone per organization/profile-id
  pair). `profile_assessment_configs` is modeled as a repeating nested block via `dynamic`, not a
  separate child resource — the provider schema itself defines it as a `set` nested block on this
  same resource.

## Out of scope / consumed by id

- `terraform-google-apigee-organization` — required, referenced via `org_id` using the parent's own
  `.id` output (CONFIRMED via a live doc example).
- Advanced API Security add-on enablement (`google_apigee_addons_config.addons_config.api_security_config.enabled`)
  — a hard prerequisite confirmed by the live doc example's own `depends_on`, but not managed by
  this module; not yet modeled as a dedicated module in this library.

## Consumes

| Input | Type | Source module |
|---|---|---|
| `org_id` | `string` | `terraform-google-apigee-organization` (required, CONFIRMED `.id`) |

## 🔑 Required IAM Roles

- `roles/apigee.admin` or a narrower Advanced API Security administration role — organization-level
  security profile configuration.

## ☁️ GCP Prerequisites

- `apigee.googleapis.com` enabled.
- An Apigee organization must already exist.
- Advanced API Security must be enabled on the organization via `google_apigee_addons_config`'s
  `api_security_config.enabled = true` — the live doc example's own `google_apigee_security_profile_v2`
  resource declares an explicit `depends_on` against that addons config resource, confirming this
  is a hard ordering/enablement dependency, not merely a documentation suggestion.

## Emits

| Output | Description | Consumed by |
|---|---|---|
| `id` | Terraform-internal id | None in this batch |
| `name` | Computed resource name (full path) | None in this batch |
| `profile_id` | Bare resource ID (pass-through of `var.profile_id`) | `terraform-google-apigee-security-monitoring-condition` (as `profile`) |
| `create_time` | Creation timestamp | None in this batch |
| `update_time` | Last-updated timestamp | None in this batch |

No `self_link`.

## Provider gotchas

- **`org_id` -> `.id`, CONFIRMED via a live doc example** — the doc example populates
  `org_id = google_apigee_organization.apigee_org.id`.
- **`assessment` values are free-form, NOT a closed enum** — CONFIRMED via the same live example
  (`"auth-policies-check"`, `"mediation-policies-check"`, `"threat-policies-check"`), and the
  Argument Reference's own wording for `assessment` is generic boilerplate rather than an
  enumerated list. This module deliberately does NOT constrain `assessment` via `validation {}`,
  unlike `weight`, which IS a confirmed closed enum (`MINOR`/`MODERATE`/`MAJOR`).
- **Hard dependency on Advanced API Security add-on enablement** — confirmed via the live
  example's explicit `depends_on` against `google_apigee_addons_config`. A caller applying this
  module against an organization without that add-on enabled will hit an `apply`-time API error,
  not a `plan`-time failure.
- **No `labels`** — confirmed absent.

## Design decisions

- `profile_assessment_configs` is modeled as `list(object(...))` rendered via `dynamic`, matching
  the provider's own `set` nested block — Terraform accepts a list-typed variable feeding a `set`
  nested block without issue.
