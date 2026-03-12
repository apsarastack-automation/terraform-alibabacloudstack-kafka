Create Topics for a Single-instance Alibaba Cloud Message Queue for Kafka (AliKafka) Environment

This root module is designed to **manage an existing Kafka instance** (referenced by its instance ID) on Alibaba Cloud Stack and **bulk-create Topics** for it. It does *not* create new Kafka instances; instead, it reuses the pre-existing `cluster-private-paas-default` instance and focuses exclusively on Topic lifecycle management.

## Features

- ✅ **Reuse a specified Kafka instance**: Hardcoded to use the existing AliKafka instance with ID `cluster-private-paas-default`  
- ✅ **Bulk create/update/destroy Topics**: Dynamically manage Topic configurations (e.g., partition count, remarks) based on the `topic_definitions` variable  
- ✅ **Output key connection information**: Provides SASL plaintext and SSL endpoints for seamless downstream application integration  
- ✅ **Zero-configuration out-of-the-box experience**: Reasonable default parameters — no additional network or specification configuration required  

> ⚠️ **Note**: This module **does not support** creating new Kafka instances, configuring SASL users/ACLs, setting up VPCs, or adjusting instance specifications. For these capabilities, please directly use the submodule `../../modules/kafka_instance`.

## Usage

### Basic Usage: Create Topics for the Default Instance

```hcl
module "kafka" {
  source = "<Module Path>"  # Replace with the actual path to this root module

  topic_definitions = {
    "user-events" = {
      partition_num = 12
      remark        = "User behavioral event stream"
    }
    "order-logs" = {
      partition_num = 6
      remark        = "Order processing logs"
    }
  }
}
```

### Advanced Usage: Specify Only Partial Parameters (Others Use Defaults)

```hcl
module "kafka" {
  source = "<Module Path>"

  topic_definitions = {
    "metrics" = {
      partition_num = 3  # Explicitly specify partition count
      # `remark` uses the default empty string
    }
  }
}
```

## Environment Dependencies

### Terraform Core

| Name      | Version   |
|-----------|-----------|
| Terraform | >= 1.5.6  |

### Provider

| Name              | Version                 |
|-------------------|-------------------------|
| alibabacloudstack | >= 3.18.24, < 3.19.0    |

## Module Variables

### Input Variables

| Name                | Description                                                                                                                              | Type                                                                                                               | Default | Required |
|---------------------|------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------|---------|----------|
| `topic_definitions` | A mapping from Topic names to their configurations. Each Topic supports `partition_num` (number of partitions; default `1`) and `remark` (description; default `""`) | `map(object({ partition_num = optional(number, 1), remark = optional(string, "") }))` | `{}`    | No       |

### Output Variables

| Name                   | Description                                           |
|------------------------|-------------------------------------------------------|
| `kafka_instance_id`    | Kafka instance ID (fixed as `cluster-private-paas-default`) |
| `kafka_instance_name`  | Kafka instance name (retrieved from Alibaba Cloud resources) |
| `kafka_topic_names`    | List of all Topic names currently created/managed     |
| `sasl_plaintext_endpoint` | SASL plaintext endpoint address for the instance     |
| `sasl_ssl_endpoint`    | SASL SSL endpoint address for the instance            |

## Examples

For more usage scenarios, see the [`examples/`](./examples) directory (if available):
- `create-topics-for-default-cluster` — Creates multiple Topics for the default cluster  
- `update-topic-partitions` — Modifies the partition count of an existing Topic  

## Notes

- This module is **strictly bound to the Kafka instance with ID `cluster-private-paas-default`** and does *not* accept custom instance IDs or creation of new instances.  
- The `partition_num` of a Topic supports updates (scaling up), but Alibaba Cloud platform restrictions **prohibit reducing the number of partitions** — please carefully set the initial value.  
- The `remark` field is purely descriptive and has no impact on runtime behavior.  
- All output values are sourced from underlying submodules; ensure the underlying `../../modules/kafka_instance` module correctly implements data source query logic.  
- If `topic_definitions` is empty (default `{}`), no Topics will be created, and `kafka_topic_names` will output an empty list.