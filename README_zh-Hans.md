# 阿里云消息队列 Kafka（AliKafka）Terraform 模块

该模块用于在阿里云 Stack 上创建 **AliKafka 实例、Topic 和 SASL 用户**，并可选地配置 **VPC 网络**。

## 功能特性

- 创建新的 AliKafka 实例
- 自动创建一个或多个 Kafka Topic（通过 `topic_definitions` 定义）
- 可选：创建 SASL 用户用于认证
- 可选：配置 SASL ACL 进行访问控制
- 支持 VPC 网络配置

> ⚠️ **注意**：本模块**不支持**使用已有 Kafka 实例（即不接受 `kafka_instance_id`）。如需为现有实例创建 Topic，请使用其他示例。

## 使用方法

### 基础用法：创建 Kafka 实例和 Topic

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
      remark        = "用户事件 Topic"
    }
    order_topic = {
      partition_num = 8
      remark        = "订单事件 Topic"
    }
  }
}
```

### 高级用法：启用 SASL 认证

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
      remark        = "SASL 安全 Topic"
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

### 高级用法：配置 VPC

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
      remark        = "VPC 内 Topic"
    }
  }
}
```

## 要求

| 名称 | 版本 |
|------|------|
| Terraform | >= 1.5.6 |

## 提供商

| 名称 | 版本 |
|------|------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## 输入变量

| 名称 | 描述 | 类型 | 默认值 | 必需 |
|------|------|------|--------|------|
| `name` | Kafka 实例名称 | `string` | - | 是 |
| `zone_id` | 实例的可用区 ID | `string` | - | 是 |
| `spec` | 实例规格 | `string` | `"Broker4C16G"` | 否 |
| `cpu_type` | 资源的 CPU 类型 | `string` | `"Intel"` | 否 |
| `description` | Kafka 实例描述 | `string` | `""` | 否 |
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
| `kafka_instance_id` | 创建的 Kafka 实例 ID |
| `kafka_instance_name` | 创建的 Kafka 实例名称 |
| `kafka_topic_names` | 创建的 Topic 名称列表 |
| `sasl_plaintext_endpoint` | SASL 明文接入点 |
| `sasl_ssl_endpoint` | SASL SSL 接入点 |
| `sasl_user_ids` | 创建的 SASL 用户 ID |

## 示例

更多使用场景请参见 [`examples/`](./examples) 目录：
- `create-kafka-instance-with-topics`
- `create-kafka-instance-with-sasl`

## 注意事项

- 本模块**总是创建新的 Kafka 实例**，不支持操作已有实例。
- Topic 创建后，**分区数不能减少**（只能增加）。
- SASL 用户需要在实例上设置 `sasl = true`。
