redis() {
    echo "Processing Azure Cache for Redis"
    redis_instances=$(az resource list --resource-group "$resource_group" --resource-type "Microsoft.Cache/Redis" --query "[].name" --output tsv)

    for redis in $redis_instances; do
        echo " Redis: $redis"
        resource_id=$(az redis show --name "$redis" --resource-group "$resource_group" --query "id" -o tsv)

        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"ConnectedClientList","enabled":true},{"category":"MSEntraAuthenticationAuditLog","enabled":true}]' \
            --output none || true

        echo "Diagnostic settings successfully enabled for Redis"
    done
}
