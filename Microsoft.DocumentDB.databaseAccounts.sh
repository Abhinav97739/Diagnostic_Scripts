cosmosdb() {
    echo "Processing Cosmos DB"
    cosmos_accounts=$(az resource list --resource-group "$resource_group" --resource-type "Microsoft.DocumentDB/databaseAccounts" --query "[].name" --output tsv)
    echo "${cosmos_accounts}"
    for cosmos in $cosmos_accounts; do
        echo " Cosmos DB: $cosmos"
        resource_id=$(az cosmosdb show --name "$cosmos" --resource-group "$resource_group" --query "id" -o tsv)
        echo "${resource_id}"
        az monitor diagnostic-settings create \
            --name "stream-to-eventhub" \
            --resource "$resource_id" \
            --event-hub "$eventhub_name" \
            --event-hub-rule "$eventhub_auth_rule_id" \
            --logs '[{"category":"DataPlaneRequests","enabled":true},{"category":"PartitionKeyRUConsumption","enabled":true}]' \
            --output none || true

        echo "Diagnostic settings successfully enabled for Cosmos DB"
    done
}
