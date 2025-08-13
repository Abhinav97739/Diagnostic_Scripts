dataexplorer() {
    echo "Processing Azure Data Explorer (Kusto)"
    kusto_clusters=$(az resource list --resource-group "$resource_group" --resource-type "Microsoft.Kusto/Clusters" --query "[].name" --output tsv)

    for cluster in $kusto_clusters; do
        echo " Data Explorer: $cluster"
        resource_id=$(az kusto cluster show --name "$cluster" --resource-group "$resource_group" --query "id" -o tsv)
        echo "${resource_id}"
        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"SucceededIngestion","enabled":true},{"category":"FailedIngestion","enabled":true}]' \
            --output none || true

        current_status=$(az kusto cluster show --name "$cluster" --resource-group "$resource_group" --query "state" -o tsv)
        update="false"
        if [ "$action" = "stop" ] && [ "$current_status" = "Running" ]; then update="true"; fi
        if [ "$action" = "start" ] && [ "$current_status" = "Stopped" ]; then update="true"; fi

        if [ "$update" = "true" ]; then
            echo "$action on Data Explorer: $cluster"
            az kusto cluster "$action" --name "$cluster" --resource-group "$resource_group" --output none
        else
            echo "$cluster already $current_status"
        fi
        echo "Diagnostic settings successfully enabled for Data Explorer"
    done
 }
