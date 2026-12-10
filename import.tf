##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

locals {
  # all_alert_configurations is sensitive because its notification entries carry
  # secrets. Only the non-secret IDs needed for the import statements are kept,
  # so the result can be declassified for the imported_kms_alert_statement output.
  kms_alert_ids = nonsensitive([
    for alert in module.project.all_alert_configurations : {
      project_id             = alert.project_id
      alert_configuration_id = alert.alert_configuration_id
    }
    if alert.event_type == "AWS_ENCRYPTION_KEY_NEEDS_ROTATION"
  ])
  kms_alert_import = [
    for alert in local.kms_alert_ids :
    "import 'mongodbatlas_alert_configuration.kms_alert[0]' '${alert.project_id}-${alert.alert_configuration_id}'"
  ]
}
