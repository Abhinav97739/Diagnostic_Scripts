servicebus() {
    echo "Processing Service Bus"
    servicebus_namespaces=$(az resource list \
        --resource-group "$resource_group" \
        --resource-type "Microsoft.ServiceBus/namespaces" \
        --query "[].name" \
        --output tsv)

    for i in $servicebus_namespaces; do
        echo " Namespace: $i"
        resource_id=$(az servicebus namespace show \
            --resource-group "$resource_group" \
            --name "$i" \
            --query "id" \
            -o tsv)
        echo "Resource ID: $resource_id"

        echo "Enabling diagnostics for $i"
        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --resource-group "$resource_group" \
            --logs '[
                {"category":"OperationalLogs","enabled":true},
                {"category":"DiagnosticErrorLogs","enabled":true},
                {"category":"RuntimeAuditLogs","enabled":true}
            ]' \
            --output none || true
    done
}


 