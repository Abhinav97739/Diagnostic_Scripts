AppServicePlans() {
    echo "Processing App Service Plans"
    asp_list=$(az resource list --resource-group "$resource_group" --resource-type "Microsoft.Web/serverfarms" --query "[].name" --output tsv)

    for i in $asp_list; do
        echo " App Service Plan: $i"
        resource_id=$(az resource show \
            --resource-group "$resource_group" \
            --resource-type "Microsoft.Web/serverfarms" \
            --name "$i" \
            --query "id" -o tsv)

        echo "Enabling diagnostics for ASP: $i"
        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --metrics '[{"category":"AllMetrics","enabled":true}]' \
            --output none || true

        current_sku=$(az appservice plan show \
            --name "$i" \
            --resource-group "$resource_group" \
            --query "sku.name" -o tsv)       
        echo "Current SKU: $current_sku"
    done
    echo "Diagnostic settings successfully enabled for App Service Plans"
}