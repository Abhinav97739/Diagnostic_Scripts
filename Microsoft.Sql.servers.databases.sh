SqlDatabases() {
    echo "Processing SQL Databases"

    sql_servers=$(az sql server list \
        --resource-group "$resource_group" \
        --query "[].name" -o tsv)

    for sql_server_name in $sql_servers; do
        echo "Server: $sql_server_name"

        sql_databases=$(az sql db list \
            --resource-group "$resource_group" \
            --server "$sql_server_name" \
            --query "[?name!='master'].name" -o tsv)

        for db_name in $sql_databases; do
            echo "  Database: $db_name"

            resource_id=$(az sql db show \
                --resource-group "$resource_group" \
                --server "$sql_server_name" \
                --name "$db_name" \
                --query "id" -o tsv)

            echo "  Enabling diagnostics for $db_name"
            az monitor diagnostic-settings create \
                --name "sql-to-eventhub" \
                --resource "$resource_id" \
                --event-hub "$eventhub_name" \
                --event-hub-rule "$eventhub_auth_rule_id" \
                --logs '[{"category":"SQLInsights","enabled":true},{"category":"AutomaticTuning","enabled":true},{"category":"Timeouts","enabled":true},{"category":"QueryStoreWaitStatistics","enabled":true},{"category":"SQLSecurityAuditEvents","enabled":true},{"category":"Blocks","enabled":true},{"category":"DatabaseWaitStatistics","enabled":true},{"category":"Deadlocks","enabled":true},{"category":"DevOpsOperationsAudit","enabled":true},{"category":"QueryStoreRuntimeStatistics","enabled":true},{"category":"Errors","enabled":true}]' \
                --metrics '[{"category":"Basic","enabled":true}]' \
                --output none || true

            current_status=$(az sql db show \
                --resource-group "$resource_group" \
                --server "$sql_server_name" \
                --name "$db_name" \
                --query "status" -o tsv)

            echo "  $db_name is currently $current_status"
        done
    done
    echo "Diagnostic settings successfully enabled for SQL Databases"
}