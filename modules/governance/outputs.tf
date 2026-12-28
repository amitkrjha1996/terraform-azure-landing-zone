output "policy_assignment_id" {
  description = "Resource ID of the Environment tag audit policy assignment."
  value       = azurerm_resource_group_policy_assignment.require_environment_tag.id
}
