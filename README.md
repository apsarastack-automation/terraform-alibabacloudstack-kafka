=====
# Alibaba Cloud Message Queue for Apache Kafka (AliKafka) Terraform Module

This module creates **AliKafka instances, topics, and SASL users** on Alibaba Cloud Stack, and optionally configures **VPC networking**.

## Features

- Creates a new AliKafka instance (supports specifying specifications, number of brokers, disk configuration, etc.)
- Automatically creates one or more Kafka topics (defined via `topic_definitions`)
- Optional: Creates SASL users for authentication (supports `plain`/`scram` types)
- Optional: Configures SASL ACLs for fine-grained access control
- Supports VPC network configuration (reuses existing VSwitch/VPC)

> ⚠️ **Note**: This module **supports reusing an existing Kafka instance** (via the `kafka_instance_id` parameter) *or* creating a new instance (via the `name` parameter). These two options are mutually exclusive: **exactly one must be provided**.

## Usage

### Basic Usage: Create Kafka Instance and Topics

```hcl
module "kafka" {
  source = "<Module Path>"

  name     = "my-kafka-instance"
  spec     = "Broker4C16G"
  cpu_type = "Intel"
  replicas = 3
  disk_num = 2

  topic_definitions = {
    user_topic = {
      partition_num = 12
      remark        = "User events topic"
    }
    order_topic = {
      partition_num = 8
      remark        = "Order events topic"
    }
  }
}
```

### Advanced Usage: Reuse Existing Kafka Instance and Create Topics/SASL Resources

```hcl
module "kafka" {
  source = "<Module Path>"

  kafka_instance_id = "alikafka-cn-xxxxxxxxx"  # Must be an existing instance ID

  topic_definitions = {
    existing_topic = {
      partition_num = 6
      remark        = "Add a new topic to an existing instance"
    }
  }

  sasl_users = {
    app_producer = {
      password = "AppPass123!"
      type     = "scram"
    }
  }

  sasl_acls = [
    {
      username                  = "app_producer"
      acl_resource_type         = "Topic"
      acl_resource_name         = "existing_topic"
      acl_resource_pattern_type = "LITERAL"
      acl_operation_type        = "Write"
    }
  ]
}
```

### Advanced Usage: New Instance with SASL Authentication Enabled

```hcl
module "kafka" {
  source = "<Module Path>"

  name      = "secure-kafka"
  spec      = "Broker4C16G"
  cpu_type  = "Intel"
  sasl      = true
  plaintext = true

  topic_definitions = {
    secure_topic = {
      partition_num = 6
      remark        = "SASL-secured topic"
    }
  }

  sasl_users = {
    producer = {
      password = "SecurePassword123!"
      type     = "scram"
    }
    consumer = {
      password = "SecurePassword456!"
      type     = "scram"
    }
  }

  sasl_acls = [
    {
      username                  = "producer"
      acl_resource_type         = "Topic"
      acl_resource_name         = "secure_topic"
      acl_resource_pattern_type = "LITERAL"
      acl_operation_type        = "Write"
    },
    {
      username                  = "consumer"
      acl_resource_type         = "Topic"
      acl_resource_name         = "secure_topic"
      acl_resource_pattern_type = "LITERAL"
      acl_operation_type        = "Read"
    }
  ]
}
```

### Advanced Usage: Configure VPC Networking (Reuse Existing VSwitch/VPC)

```hcl
module "kafka" {
  source = "<Module Path>"

  name       = "vpc-kafka"
  spec       = "Broker4C16G"
  cpu_type   = "Intel"
  vswitch_id = "vsw-xxxxxxxx"
  vpc_id     = "vpc-xxxxxxxx"

  topic_definitions = {
    vpc_topic = {
      partition_num = 10
      remark        = "Topic within VPC"
    }
  }
}
```

## Environment Dependencies

### Terraform Core

| Name      | Version |
|-----------|---------|
| Terraform | >= 1.5.6 |

### Provider

| Name             | Version               |
|------------------|-----------------------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## Module Variables

### Input Variables

| Name                 | Description                                                                                                                | Type                                                                                                                                  | Default Value          | Required |
|----------------------|----------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------|--------------------------|----------|
| `kafka_instance_id`  | Existing Kafka instance ID; if set, skips instance creation and manages only topics/SASL resources                         | `string`                                                                                                                              | `""`                     | No       |
| `name`               | Name for a new Kafka instance; required if `kafka_instance_id` is empty                                                    | `string`                                                                                                                              | `""`                     | No       |
| `spec`               | Kafka instance specification                                                                                                 | `string`                                                                                                                              | `"Broker4C16G"`          | No       |
| `cpu_type`           | CPU type (e.g., `"Intel"` or `"AMD"`)                                                                                      | `string`                                                                                                                              | `"Intel"`                | No       |
| `replicas`           | Number of brokers                                                                                                            | `number`                                                                                                                              | `3`                      | No       |
| `disk_num`           | Number of disks per broker                                                                                                   | `number`                                                                                                                              | `2`                      | No       |
| `sasl`               | Whether to enable SASL endpoint type                                                                                         | `bool`                                                                                                                                | `false`                  | No       |
| `plaintext`          | Whether to enable PLAINTEXT endpoint type                                                                                    | `bool`                                                                                                                                | `true`                   | No       |
| `vswitch_id`         | Existing VSwitch ID (for network configuration)                                                                            | `string`                                                                                                                              | `""`                     | No       |
| `vpc_id`             | Existing VPC ID (for network configuration)                                                                                  | `string`                                                                                                                              | `""`                     | No       |
| `topic_definitions`  | Map from topic name to configuration (supports `partition_num`, `remark`)                                                   | `map(object({ partition_num = optional(number, 1), remark = optional(string, "") }))`                                              | `{}`                     | No       |
| `sasl_users`         | Map from SASL username to configuration (`password` required; `type` optional, defaults to `"plain"`)                        | `map(object({ password = string, type = optional(string, "plain") }))`                                                               | `{}`                     | No       |
| `sasl_acls`          | List of SASL ACL configurations (must specify `username`, `acl_resource_type`, `acl_resource_name`, `acl_resource_pattern_type`, `acl_operation_type`) | `list(object({ username = string, acl_resource_type = string, acl_resource_name = string, acl_resource_pattern_type = string, acl_operation_type = string }))` | `[]`                     | No       |

> 💡 **Mutual Exclusion Rule**: Exactly one of `kafka_instance_id` and `name` must be provided. Providing neither will cause validation failure.

### Output Variables

| Name                      | Description                                                                                       |
|---------------------------|-------------------------------------------------------------------------------------------------------|
| `kafka_instance_id`       | Kafka instance ID (either newly created or reused)                                                  |
| `kafka_instance_name`     | Kafka instance name                                                                                 |
| `kafka_topic_names`       | List of created Kafka topic names                                                                   |
| `sasl_plaintext_endpoint` | SASL plaintext endpoint (valid only when `sasl = true`)                                             |
| `sasl_ssl_endpoint`       | SASL SSL endpoint (valid only when `sasl = true`)                                                 |
| `sasl_user_ids`           | List of created SASL user IDs                                                                      |

## Examples

For more usage scenarios, see the [`examples/`](./examples) directory:
- `create-kafka-instance-with-topics`
- `attach-to-existing-kafka-instance`
- `create-kafka-with-sasl-and-acls`
- `create-kafka-in-vpc`

## Notes

- **Instance Reuse Logic**: When `kafka_instance_id` is provided, the module skips instance creation and manages only topics, SASL users, and ACLs; all network parameters (`vswitch_id`, `vpc_id`) will be ignored.
- **Topic Partition Changes**: After topic creation, the number of partitions may only be increased—not decreased.
- **SASL Dependency**: If `sasl_users` or `sasl_acls` are configured, `sasl = true` must also be set; otherwise, resource creation will fail.
- **ACL Configuration Prerequisite**: Any `username` referenced in `sasl_acls` must already be defined in `sasl_users`.
- **Security Recommendation**: In production environments, use `type = "scram"` and enable `sasl_ssl_endpoint`.