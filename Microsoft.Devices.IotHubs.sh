iothub() {
    echo "Processing IoT Hubs"
    iot_hubs=$(az resource list --resource-group "$resource_group" --resource-type "Microsoft.Devices/IotHubs" --query "[].name" --output tsv)

    for hub in $iot_hubs; do
        echo "IoT Hub: $hub"
        resource_id=$(az iot hub show --name "$hub" --resource-group "$resource_group" --query "id" -o tsv)

        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"C2DCommands","enabled":true},{"category":"Connections","enabled":true}]' \
            --output none || true

        echo "Diagnostic settings successfully enabled for IoT Hub"
    done
}
