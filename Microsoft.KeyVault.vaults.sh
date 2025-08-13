keyvault() {
    echo "Processing Key Vaults"

    key_vaults=$(az resource list \
        --resource-group "$resource_group" \
        --resource-type "Microsoft.KeyVault/vaults" \
        --query "[].name" -o tsv)

    for kv in $key_vaults; do
        echo " Vault: $kv"
        resource_id=$(az keyvault show \
            --resource-group "$resource_group" \
            --name "$kv" \
            --query "id" -o tsv)

        echo "Enabling diagnostics for $kv"
        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"AuditEvent","enabled":true},{"category":"AzurePolicyEvaluationDetails","enabled":true}]' \
            --output none || true
    done

    echo "Diagnostic settings successfully enabled for Key Vaults"
}
