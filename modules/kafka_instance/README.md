# Alibaba Cloud Kafka (AliKafka) Terraform Module

This module manages Alibaba Cloud Message Queue Kafka (AliKafka) instances and resources on Alibaba Cloud Stack, supporting:
- **Creating a new Kafka instance** and configuring topics
- **Creating SASL users** for authentication
- **Configuring SASL ACLs** for access control
- **VPC network configuration**

## Supported Resources

* [alibabacloudstack_alikafka_instance](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/alikafka_instance)
* [alibabacloudstack_alikafka_topic](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/alikafka_topic)
* [alibabacloudstack_alikafka_sasl_user](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/alikafka_sasl_user)
* [alibabacloudstack_alikafka_sasl_acl](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/alikafka_sasl_acl)

## Usage Examples

### Scenario 1: Create a new Kafka instance and topics

```hcl
module "kafka" {
  source = "./terraform-alibabacloudstack-kafka"

  name        = "my-kafka-instance"
  description = "Terraform managed Kafka instance"
  zone_id     = "cn-hangzhou-a"
  spec        = "Broker4C16G"
  cpu_type    = "Intel"

  topic_definitions = {
    topic1 = {
      partition_num = 12
      remark        = "Topic for application events"
    }
    topic2 = {
      partition_num = 6
      remark        = "Topic for logs"
    }
  }
}
```

### Scenario 2: Create Kafka instance with SASL authentication

```hcl
module "kafka" {
  source = "./terraform-alibabacloudstack-kafka"

  name        = "secure-kafka"
  zone_id     = "cn-hangzhou-a"
  spec        = "Broker4C16G"
  cpu_type    = "Intel"
  sasl        = true
  plaintext   = true

  topic_definitions = {
    secure_topic = {
      partition_num = 8
      remark        = "Secure topic"
    }
  }

  sasl_users = {
    producer = {
      password = "SecurePass123!"
      type     = "scram"
    }
    consumer = {
      password = "SecurePass456!"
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

### Scenario 3: Create Kafka instance with VPC configuration

```hcl
module "kafka" {
  source = "./terraform-alibabacloudstack-kafka"

  name        = "vpc-kafka"
  zone_id     = "cn-hangzhou-a"
  spec        = "Broker4C16G"
  cpu_type    = "Intel"
  vswitch_id  = "vsw-xxxxxxxx"
  vpc_id      = "vpc-xxxxxxxx"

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
| terraform | >= 1.5.6 |

## Providers

| Name | Version |
|------|---------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## Input Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `name` | Name of the Kafka instance | `string` | - | Yes |
| `description` | Description of the Kafka instance | `string` | `""` | No |
| `zone_id` | The zone ID of the instance | `string` | - | Yes |
| `spec` | The spec of the instance | `string` | `"Broker4C16G"` | No |
| `cpu_type` | The CPU type of the resource | `string` | `"Intel"` | No |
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
| `kafka_instance_id` | ID of the Kafka instance |
| `kafka_instance_name` | Name of the Kafka instance |
| `kafka_topic_names` | List of Kafka topic names that were created |
| `sasl_plaintext_endpoint` | SASL plaintext endpoint |
| `sasl_ssl_endpoint` | SASL SSL endpoint |
| `sasl_user_ids` | IDs of created SASL users |

## Notes

* SASL users require `sasl = true` to be set on the instance.
* Once a topic is created, **its partition number cannot be reduced** (only increased).
* The `sasl_acls` configuration requires both `sasl = true` and the corresponding SASL users to be created.

## Reporting Issues

If you encounter any issues while using this module, please open an issue in the [provider repository](https://github.com/aliyun/terraform-provider-alibabacloudstack/issues/new).

> **Note**: Please do **not** open issues in this module's repository.

## Authors

Created and maintained by the Alibaba Cloud Terraform Team.

## License

MIT License. See LICENSE for details.

## References

* [Terraform Provider for Alibaba Cloud Stack (GitHub)](https://github.com/aliyun/terraform-provider-alibabacloudstack)
* [Terraform Provider Registry](https://registry.terraform.io/providers/aliyun/alibabacloudstack)
* [Provider Documentation](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs)
