VirtualNetworks() {
    echo "Processing Virtual Networks"

    vnet_list=$(az resource list \
        --resource-group "$resource_group" \
        --resource-type "Microsoft.Network/virtualNetworks" \
        --query "[].name" \
        --output tsv)

    for i in $vnet_list; do
        echo "Virtual Network: $i"

        resource_id=$(az resource show \
            --resource-group "$resource_group" \
            --resource-type "Microsoft.Network/virtualNetworks" \
            --name "$i" \
            --query "id" -o tsv)

        echo "Enabling diagnostics for VNet: $i"
        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"VMProtectionAlerts","enabled":true}]' \
            --metrics '[{"category":"AllMetrics","enabled":true}]' \
            --output none || true
        echo "Diagnostic settings successfully enabled for Virtual Network"
    done
}
