resource "azurerm_policy_definition" "require_environment_tag" {
  name         = "audit-require-environment-tag"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Audit resources missing the Environment tag"
  description  = "Audits indexed resources in this landing zone when the Environment tag is missing."
  policy_rule  = jsonencode({
    if = {
      allOf = [
        {
          field  = "type"
          notIn  = ["Microsoft.Resources/resourceGroups"]
        },
        {
          field  = "tags['Environment']"
          exists = "false"
        }
      ]
    }
    then = {
      effect = "audit"
    }
  })
  metadata     = jsonencode({
    category = "Tags"
    version  = "1.0.0"
  })
}

resource "azurerm_resource_group_policy_assignment" "require_environment_tag" {
  name                 = "audit-environment-tag"
  display_name         = "Audit missing Environment tags"
  description          = "Audit resources in the landing zone that do not have an Environment tag."
  resource_group_id    = var.resource_group_id
  policy_definition_id = azurerm_policy_definition.require_environment_tag.id
}
