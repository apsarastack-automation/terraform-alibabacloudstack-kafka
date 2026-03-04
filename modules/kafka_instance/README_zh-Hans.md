# 阿里云消息队列 Kafka（AliKafka）Terraform 模块

该模块用于在阿里云 Stack 上管理消息队列 Kafka（AliKafka）实例和资源，支持：
- **创建新的 Kafka 实例** 并配置 Topic
- **创建 SASL 用户** 用于认证
- **配置 SASL ACL** 进行访问控制
- **VPC 网络配置**

## 支持资源

* [alibabacloudstack_alikafka_instance](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/alikafka_instance)
* [alibabacloudstack_alikafka_topic](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/alikafka_topic)
* [alibabacloudstack_alikafka_sasl_user](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/alikafka_sasl_user)
* [alibabacloudstack_alikafka_sasl_acl](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/alikafka_sasl_acl)

## 使用方法

### 场景 1：创建新的 Kafka 实例和 Topic

```hcl
module "kafka" {
  source = "./terraform-alibabacloudstack-kafka"

  name        = "my-kafka-instance"
  description = "Terraform 管理的 Kafka 实例"
  zone_id     = "cn-hangzhou-a"
  spec        = "Broker4C16G"
  cpu_type    = "Intel"

  topic_definitions = {
    topic1 = {
      partition_num = 12
      remark        = "应用事件 Topic"
    }
    topic2 = {
      partition_num = 6
      remark        = "日志 Topic"
    }
  }
}
```

### 场景 2：创建带 SASL 认证的 Kafka 实例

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
      remark        = "安全 Topic"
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

### 场景 3：创建带 VPC 配置的 Kafka 实例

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
      remark        = "VPC 内 Topic"
    }
  }
}
```

## 要求

| 名称 | 版本 |
|------|------|
| terraform | >= 1.5.6 |

## 提供商

| 名称 | 版本 |
|------|------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## 输入变量

| 名称 | 描述 | 类型 | 默认值 | 必需 |
|------|------|------|--------|------|
| `name` | Kafka 实例名称 | `string` | - | 是 |
| `description` | Kafka 实例描述 | `string` | `""` | 否 |
| `zone_id` | 实例的可用区 ID | `string` | - | 是 |
| `spec` | 实例规格 | `string` | `"Broker4C16G"` | 否 |
| `cpu_type` | 资源的 CPU 类型 | `string` | `"Intel"` | 否 |
| `replicas` | Broker 数量 | `number` | `3` | 否 |
| `disk_num` | 每个 Broker 的磁盘数 | `number` | `2` | 否 |
| `sasl` | 是否启用 SASL 接入点 | `bool` | `false` | 否 |
| `plaintext` | 是否启用 PLAINTEXT 接入点 | `bool` | `true` | 否 |
| `vswitch_id` | VPC 配置使用的 VSwitch ID | `string` | `""` | 否 |
| `vpc_id` | VPC 配置使用的 VPC ID | `string` | `""` | 否 |
| `topic_definitions` | Topic 名称到配置的映射 | `map(object)` | `{}` | 否 |
| `sasl_users` | SASL 用户名到配置的映射 | `map(object)` | `{}` | 否 |
| `sasl_acls` | SASL ACL 配置列表 | `list(object)` | `[]` | 否 |

## 输出变量

| 名称 | 描述 |
|------|------|
| `kafka_instance_id` | Kafka 实例 ID |
| `kafka_instance_name` | Kafka 实例名称 |
| `kafka_topic_names` | 创建的 Kafka Topic 名称列表 |
| `sasl_plaintext_endpoint` | SASL 明文接入点 |
| `sasl_ssl_endpoint` | SASL SSL 接入点 |
| `sasl_user_ids` | 创建的 SASL 用户 ID |

## 注意事项

* SASL 用户需要在实例上设置 `sasl = true`。
* Topic 创建后，**分区数不能减少**（只能增加）。
* `sasl_acls` 配置需要同时设置 `sasl = true` 并创建对应的 SASL 用户。

## 提交问题

如果您在使用此模块时遇到任何问题，请提交 [provider issue](https://github.com/aliyun/terraform-provider-alibabacloudstack/issues/new) 并告知我们。

**注意：** 不建议在此仓库上提交 issue。

## 作者

由阿里云 Terraform 团队创建和维护

## 许可证

MIT 许可证。详情请参见 LICENSE。

## 参考

* [Terraform-Provider-Alibabacloudstack Github](https://github.com/aliyun/terraform-provider-alibabacloudstack)
* [Terraform-Provider-Alibabacloudstack Release](https://registry.terraform.io/providers/aliyun/alibabacloudstack)
* [Terraform-Provider-Alibabacloudstack 文档](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs)
