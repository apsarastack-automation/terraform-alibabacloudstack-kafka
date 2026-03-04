# 阿里云消息队列 Kafka（AliKafka）Terraform 模块

该模块用于在阿里云 Stack 上创建 **AliKafka 实例、Topic 和 SASL 用户**，并可选地配置 **VPC 网络**。

## 功能特性

- 创建新的 AliKafka 实例（支持指定规格、Broker 数量、磁盘配置等）
- 自动创建一个或多个 Kafka Topic（通过 `topic_definitions` 定义）
- 可选：创建 SASL 用户用于认证（支持 `plain`/`scram` 类型）
- 可选：配置 SASL ACL 进行细粒度访问控制
- 支持 VPC 网络配置（可复用现有 VSwitch/VPC）

> ⚠️ **注意**：本模块**支持复用已有 Kafka 实例**（通过 `kafka_instance_id` 参数），也支持创建新实例（通过 `name` 参数）。二者互斥：必须且仅能提供其一。

## 使用方法

### 基础用法：创建 Kafka 实例和 Topic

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
      remark        = "用户事件 Topic"
    }
    order_topic = {
      partition_num = 8
      remark        = "订单事件 Topic"
    }
  }
}
```

### 高级用法：复用已有 Kafka 实例并创建 Topic/SASL 资源

```hcl
module "kafka" {
  source = "<Module Path>"

  kafka_instance_id = "alikafka-cn-xxxxxxxxx"  # 必须为已存在的实例 ID

  topic_definitions = {
    existing_topic = {
      partition_num = 6
      remark        = "为已有实例新增 Topic"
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

### 高级用法：启用 SASL 认证的新实例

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
      remark        = "SASL 安全 Topic"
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

### 高级用法：配置 VPC 网络（复用现有 VSwitch/VPC）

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
      remark        = "VPC 内 Topic"
    }
  }
}
```

## 环境依赖

### Terraform Core

| 名称 | 版本 |
|------|------|
| Terraform | >= 1.5.6 |

### Provider

| 名称 | 版本 |
|------|------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## 模块变量

### 输入变量

| 名称 | 描述 | 类型 | 默认值 | 必需 |
|------|------|------|--------|------|
| `kafka_instance_id` | 已有 Kafka 实例 ID；若设置，则跳过实例创建，仅管理 Topic/SASL 资源 | `string` | `""` | 否 |
| `name` | 新 Kafka 实例名称；若 `kafka_instance_id` 为空，则必须提供 | `string` | `""` | 否 |
| `spec` | Kafka 实例规格 | `string` | `"Broker4C16G"` | 否 |
| `cpu_type` | CPU 类型（如 `"Intel"` 或 `"AMD"`） | `string` | `"Intel"` | 否 |
| `replicas` | Broker 数量 | `number` | `3` | 否 |
| `disk_num` | 每个 Broker 的磁盘数量 | `number` | `2` | 否 |
| `sasl` | 是否启用 SASL 接入点类型 | `bool` | `false` | 否 |
| `plaintext` | 是否启用 PLAINTEXT 接入点类型 | `bool` | `true` | 否 |
| `vswitch_id` | 已存在 VSwitch ID（用于网络配置） | `string` | `""` | 否 |
| `vpc_id` | 已存在 VPC ID（用于网络配置） | `string` | `""` | 否 |
| `topic_definitions` | Topic 名称到配置的映射（支持 `partition_num`, `remark`） | `map(object({ partition_num = optional(number, 1), remark = optional(string, "") }))` | `{}` | 否 |
| `sasl_users` | SASL 用户名到配置的映射（`password` 必填，`type` 可选，默认 `"plain"`） | `map(object({ password = string, type = optional(string, "plain") }))` | `{}` | 否 |
| `sasl_acls` | SASL ACL 配置列表（需指定 `username`, `acl_resource_type`, `acl_resource_name`, `acl_resource_pattern_type`, `acl_operation_type`） | `list(object({ username = string, acl_resource_type = string, acl_resource_name = string, acl_resource_pattern_type = string, acl_operation_type = string }))` | `[]` | 否 |

> 💡 **互斥规则**：`kafka_instance_id` 与 `name` 必须且仅能提供其一。若两者均为空，将导致验证失败。

### 输出变量

| 名称 | 描述 |
|------|------|
| `kafka_instance_id` | Kafka 实例 ID（新建或复用的实例 ID） |
| `kafka_instance_name` | Kafka 实例名称 |
| `kafka_topic_names` | 创建的 Kafka Topic 名称列表 |
| `sasl_plaintext_endpoint` | SASL 明文接入点（仅当 `sasl = true` 时有效） |
| `sasl_ssl_endpoint` | SASL SSL 接入点（仅当 `sasl = true` 时有效） |
| `sasl_user_ids` | 创建的 SASL 用户 ID 列表 |

## 示例

更多使用场景请参见 [`examples/`](./examples) 目录：
- `create-kafka-instance-with-topics`
- `attach-to-existing-kafka-instance`
- `create-kafka-with-sasl-and-acls`
- `create-kafka-in-vpc`

## 注意事项

- **实例复用逻辑**：当提供 `kafka_instance_id` 时，模块跳过实例创建，仅管理 Topic、SASL 用户和 ACL；所有网络参数（`vswitch_id`, `vpc_id`）将被忽略。
- **Topic 分区变更**：Topic 创建后，分区数只允许增加，不支持减少。
- **SASL 依赖**：配置 `sasl_users` 或 `sasl_acls` 时，必须同时设置 `sasl = true`；否则将导致资源创建失败。
- **ACL 配置前提**：`sasl_acls` 中引用的 `username` 必须已在 `sasl_users` 中定义。
- **安全建议**：生产环境推荐使用 `type = "scram"` 并启用 `sasl_ssl_endpoint`。