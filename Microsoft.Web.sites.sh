webapp() {
    echo "Processing Web Apps and Function Apps"
    web_apps=$(az resource list --resource-group "$resource_group" --resource-type "Microsoft.Web/sites" --query "[].name" --output tsv)
 
    for web_app in $web_apps; do
        echo " App: $web_app"
        resource_id=$(az webapp show --resource-group "$resource_group" --name "$web_app" --query "id" -o tsv)
        kind=$(az webapp show --resource-group "$resource_group" --name "$web_app" --query "kind" -o tsv)
 
        echo "Enabling diagnostics for $web_app (kind: $kind)"
        if [[ "$kind" == *"functionapp"* ]]; then
            az monitor diagnostic-settings create \
                --name "stream-to-eventhub" \
                --resource "$resource_id" \
                --event-hub "$eventhub_name" \
                --event-hub-rule "$eventhub_auth_rule_id" \
                --logs '[{"category":"FunctionAppLogs","enabled":true},{"category":"AppServiceAuthenticationLogs","enabled":true}]' \
                --output none || true
        else
            az monitor diagnostic-settings create \
                --name "stream-to-eventhub" \
                --resource "$resource_id" \
                --event-hub "$eventhub_name" \
                --event-hub-rule "$eventhub_auth_rule_id" \
                --logs '[{"category":"AppServiceConsoleLogs","enabled":true},{"category":"AppServiceFileAuditLogs","enabled":true},{"category":"AppServiceAuditLogs","enabled":true},{"category":"AppServiceHTTPLogs","enabled":true},{"category":"AppServiceIPSecAuditLogs","enabled":true}]' \
                --output none || true
        fi

        current_status=$(az webapp show --resource-group "$resource_group" --name "$web_app" --query "state" -o tsv)
        update="false"
        if [ "$action" = "stop" ] && [ "$current_status" = "Running" ]; then update="true"; fi
        if [ "$action" = "start" ] && [ "$current_status" = "Stopped" ]; then update="true"; fi
 
        if [ "$update" = "true" ]; then
            echo "$action on $web_app"
            az webapp "$action" --name "$web_app" --resource-group "$resource_group" --output none
        else
            echo "$web_app already $current_status"
        fi
    done
    echo "Diagnostic settings successfully enabled for Web Apps And Function Apps"
}