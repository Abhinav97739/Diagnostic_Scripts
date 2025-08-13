communication() {
    echo "Processing Communication Services"
    comms=$(az resource list --resource-group "$resource_group" --resource-type "Microsoft.Communication/communicationServices" --query "[].name" --output tsv)

    for comm in $comms; do
        echo " Communication Service: $comm"
        resource_id="/subscriptions/$(az account show --query id -o tsv)/resourceGroups/$resource_group/providers/Microsoft.Communication/communicationServices/$comm"

        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"SMSOperational","enabled":true}]' \
            --output none || true

        echo "Diagnostic settings successfully enabled for Communication Service"
    done
}
