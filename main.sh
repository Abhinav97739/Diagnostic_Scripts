#!/bin/bash

read -p "enter resource group name: " resource_group
read -p "enter eventhub_namespace: " eventhub_namespace
read -p "enter eventhub_name: " eventhub_name
read -p "enter args(start/stop): " args


action=$(echo "$args" | tr '[:upper:]' '[:lower:]')

eventhub_auth_rule="RootManageSharedAccessKey"

eventhub_auth_rule_id=$(az eventhubs namespace authorization-rule show \
    --resource-group "$resource_group" \
    --namespace-name "$eventhub_namespace" \
    --name "$eventhub_auth_rule" \
    --query "id" -o tsv)

if [ -z "$eventhub_auth_rule_id" ]; then
    echo "Failed to resolve Event Hub authorization rule ID. Please check namespace and rule name."
    exit 1
fi

for script in *; do
    if [ "$script" != "$(basename "$0")" ] && [ -f "$script" ]; then
        source "$script"
        funcs_in_file=$(grep -E '^[a-zA-Z0-9_]+\(\)' "$script" | sed 's/().*//')
        for func_name in $funcs_in_file; do
            if declare -f "$func_name" >/dev/null; then
                "$func_name" "$@"
            fi
        done
    fi
done
 