# Alibaba Cloud Kafka (AliKafka) Terraform Module

This module creates an **AliKafka instance, topics, and SASL users** on Alibaba Cloud Stack, with optional **VPC network attachment**.

## Features

- Creates a new AliKafka instance
- Automatically creates one or more Kafka topics (defined via `topic_definitions`)
- Optionally creates SASL users for authentication
- Optionally configures SASL ACLs for access control
- Supports VPC network configuration

> ⚠️ **Note**: This module **does not support** using an existing Kafka instance (i.e., it does not accept `kafka_instance_id`). To create topics for an existing instance, please use a different example.

## Usage

### Basic Usage: Create Kafka Instance and Topics

```hcl
module "kafka" {
  source = "./terraform-alibabacloudstack-kafka"

  name     = "my-kafka-instance"
  zone_id  = "cn-hangzhou-a"
  spec     = "Broker4C16G"
  cpu_type = "Intel"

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

### Advanced Usage: Enable SASL Authentication

```hcl
module "kafka" {
  source = "./terraform-alibabacloudstack-kafka"

  name      = "secure-kafka"
  zone_id   = "cn-hangzhou-a"
  spec      = "Broker4C16G"
  cpu_type  = "Intel"
  sasl      = true
  plaintext = true

  topic_definitions = {
    secure_topic = {
      partition_num = 6
      remark        = "Secure topic for SASL"
    }
  }

  sasl_users = {
    producer = {
      password = "SecurePassword123!"
    }
    consumer = {
      password = "SecurePassword456!"
    }
  }
}
```

### Advanced Usage: With VPC Configuration

```hcl
module "kafka" {
  source = "./terraform-alibabacloudstack-kafka"

  name       = "vpc-kafka"
  zone_id    = "cn-hangzhou-a"
  spec       = "Broker4C16G"
  cpu_type   = "Intel"
  vswitch_id = "vsw-xxxxxxxx"

  topic_definitions = {
    vpc_topic = {
      partition_num = 10
      remark        = "Topic in VPC"
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| Terraform | >= 1.5.6 |

## Provider

| Name | Version |
|------|---------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## Input Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `name` | Name of the Kafka instance | `string` | - | Yes |
| `zone_id` | The zone ID of the instance | `string` | - | Yes |
| `spec` | The spec of the instance | `string` | `"Broker4C16G"` | No |
| `cpu_type` | The CPU type of the resource | `string` | `"Intel"` | No |
| `description` | Description of the Kafka instance | `string` | `""` | No |
| `replicas` | Number of brokers | `number` | `3` | No |
| `disk_num` | Number of disks per Broker | `number` | `2` | No |
| `sasl` | Enable SASL Access Point Type | `bool` | `false` | No |
| `plaintext` | Enable PLAINTEXT Access Point Type | `bool` | `true` | No |
| `vswitch_id` | VSwitch ID for VPC configuration | `string` | `""` | No |
| `vpc_id` | VPC ID for VPC configuration | `string` | `""` | No |
| `topic_definitions` | Map of topic names to their configurations | `map(object)` | `{}` | No |
| `sasl_users` | Map of SASL usernames to their configurations | `map(object)` | `{}` | No |
| `sasl_acls` | List of SASL ACL configurations | `list(object)` | `[]` | No |

## Output Values

| Name | Description |
|------|-------------|
| `kafka_instance_id` | ID of the created Kafka instance |
| `kafka_instance_name` | Name of the created Kafka instance |
| `kafka_topic_names` | List of created topic names |
| `sasl_plaintext_endpoint` | SASL plaintext endpoint |
| `sasl_ssl_endpoint` | SASL SSL endpoint |
| `sasl_user_ids` | IDs of created SASL users |

## Examples

For more usage scenarios, see the [`examples/`](./examples) directory:
- `create-kafka-instance-with-topics`
- `create-kafka-instance-with-sasl`

## Notes

- This module **always creates a new Kafka instance** and does not operate on existing instances.
- Once a topic is created, **its partition number cannot be reduced** (only increased).
- SASL users require `sasl = true` to be set on the instance.
