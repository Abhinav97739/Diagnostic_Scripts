IoTDeviceProvisioningService() {
    echo "Processing IoT Hub Device Provisioning Services"
    
    provisioning_services=$(az resource list \
        --resource-group "$resource_group" \
        --resource-type "Microsoft.Devices/provisioningServices" \
        --query "[].name" \
        --output tsv)

    for i in $provisioning_services; do
        echo "Provisioning Service: $i"
        
        resource_id=$(az iot dps show \
            --resource-group "$resource_group" \
            --name "$i" \
            --query "id" \
            -o tsv)

        echo "Enabling diagnostics for $i"
        az monitor diagnostic-settings create \
            --name "dps-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"DeviceOperations","enabled":true},{"category":"ServiceOperations","enabled":true}]' \
            --output none || true

        # DPS doesn’t have start/stop states like jobs, but we can still check provisioning state
        current_status=$(az iot dps show \
            --resource-group "$resource_group" \
            --name "$i" \
            --query "properties.state" \
            -o tsv)

        if [ "$current_status" != "Active" ]; then
            echo "Warning: $i is in $current_status state"
        else
            echo "$i is Active"
        fi
    done
}
