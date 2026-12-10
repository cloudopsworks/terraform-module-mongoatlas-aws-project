##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

# Tests run against mocked providers: no AWS or Atlas credentials are needed, so they run in CI.

mock_provider "aws" {
  mock_data "aws_region" {
    defaults = {
      region = "us-east-1"
    }
  }
}

mock_provider "mongodbatlas" {
  mock_resource "mongodbatlas_project" {
    defaults = {
      id = "000000000000000000000001"
    }
  }

  mock_data "mongodbatlas_roles_org_id" {
    defaults = {
      org_id = "000000000000000000000000"
    }
  }

  # The project module declares all_alert_configurations sensitive. One existing
  # KMS rotation alert is enough to exercise the import statement; notification
  # is left empty so the mock does not depend on the provider's notification schema.
  mock_data "mongodbatlas_alert_configurations" {
    defaults = {
      results = [
        {
          alert_configuration_id  = "000000000000000000000002"
          project_id              = "000000000000000000000001"
          id                      = "000000000000000000000002"
          created                 = "2026-01-01T00:00:00Z"
          updated                 = "2026-01-01T00:00:00Z"
          event_type              = "AWS_ENCRYPTION_KEY_NEEDS_ROTATION"
          enabled                 = false
          severity_override       = null
          matcher                 = []
          metric_threshold_config = []
          threshold_config        = []
          output                  = []
          notification            = []
        }
      ]
    }
  }
}

variables {
  name            = "test"
  organization_id = "000000000000000000000000"
  generate_import = true
  org = {
    organization_name = "example"
    organization_unit = "devops"
    environment_type  = "testing"
    environment_name  = "test"
  }
}

run "kms_alert_import_statement_is_not_sensitive" {
  # Mocked apply: the alert data source depends on the project ID, so OpenTofu
  # defers it to apply. Every provider call is mocked; no credentials needed.
  command = apply

  assert {
    condition     = output.imported_kms_alert_statement == "import 'mongodbatlas_alert_configuration.kms_alert[0]' '000000000000000000000001-000000000000000000000002'"
    error_message = "imported_kms_alert_statement should hold the import command for the existing KMS rotation alert."
  }

  assert {
    condition     = !issensitive(output.imported_kms_alert_statement)
    error_message = "imported_kms_alert_statement holds only IDs and must stay readable."
  }
}
