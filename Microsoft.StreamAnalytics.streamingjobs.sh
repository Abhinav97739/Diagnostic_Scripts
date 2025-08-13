StreamAnalyticsjobs() {
    echo "Processing StreamAnalyticsjobs"
    StreamAnalyticsjobs=$(az resource list --resource-group "$resource_group" --resource-type "Microsoft.StreamAnalytics/streamingjobs" --query "[].name" --output tsv)

    for i in $StreamAnalyticsjobs; do
        echo " Job: $i"
        resource_id=$(az stream-analytics job show --resource-group "$resource_group" --name "$i" --query "id" -o tsv)

        echo "Enabling diagnostics for $i"
        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"Execution","enabled":true},{"category":"Authoring","enabled":true}]' \
            --output none || true

        current_status=$(az stream-analytics job show \
            --resource-group "$resource_group" \
            --name "$i" \
            --query "properties.jobState" \
            -o tsv)        
        update="false"
        if [ "$action" = "stop" ] && [ "$current_status" = "Running" ]; then update="true"; fi
        if [ "$action" = "start" ] && [ "$current_status" = "Stopped" ]; then update="true"; fi

        if [ "$update" = "true" ]; then
            echo "$action on $i"
            az stream-analytics job "$action" \
                --name "$i" \
                --resource-group "$resource_group" \
                --output none
        else
            echo "$i already $current_status"
        fi
    done
    echo "Diagnostic settings successfully enabled for Stream Analytics jobs"
}
 