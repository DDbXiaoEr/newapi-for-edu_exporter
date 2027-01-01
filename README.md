# newapi_exporter

本仓库所有文件均由AI生成（因为本人是个偏瘫患者所以求轻吐槽代码质量）

[new-api](https://github.com/Calcium-Ion/new-api) (LLM API gateway) 数据导出器 —— 支持 Prometheus 指标暴露与 JSON/CSV 文件导出。

主数据从 PostgreSQL（或 MySQL）读取；请求日志可从 ClickHouse 读取。已移除 SQLite。

## 功能特性

- **双模式运行**：文件导出或 Prometheus HTTP 指标服务
- **多数据库支持**：PostgreSQL、MySQL，以及可选 ClickHouse 日志库
- **多格式输出**：JSON 和 CSV
- **Prometheus 指标**：活跃用户数、总 Token 使用量、总请求数，以及 ClickHouse 日志统计

## 快速开始

```bash
# 编译（当前平台）
make build

# 交叉编译 Linux amd64 / arm64
make build-linux

# 文件导出模式（PostgreSQL + 可选 ClickHouse）
./bin/newapi-exporter -out output -format json

# Prometheus 指标服务
./bin/newapi-exporter -serve 9090
```

## 配置

数据库连接通过配置文件指定（默认当前目录 `config.yaml`，其次 `config.yml`），也可以通过环境变量覆盖。兼容 new-api 的 `SQL_DSN` / `LOG_SQL_DSN`。

也可以直接用浏览器打开单文件页面 `config-generator.html`，通过表单生成并下载 `config.yaml`（无需联网或安装依赖）。

### 配置文件 (`config.yaml`)

```yaml
db_type: postgres        # postgres 或 mysql
output_format: json      # json 或 csv
postgres_host: localhost
postgres_port: "5432"
postgres_user: root
postgres_password: "123456"
postgres_database: newapi
postgres_sslmode: disable
clickhouse_dsn: clickhouse://default:@localhost:9000/newapi_audit
clickhouse_table: logs
quota_per_unit: 500000  # 多少 quota 记为 1 货币单位（默认 500000）
channel_names:          # 可选兜底；优先读取主库 channels 表
  1: OpenAI
  2: Claude
```

也可直接写 `postgres_dsn: postgresql://root:123456@localhost:5432/newapi?sslmode=disable`。

### 配置优先级

命令行参数 > 环境变量 > 配置文件 > 默认值

## 命令行参数

| 参数 | 默认值 | 说明 |
|---|---|---|
| `-config` | `config.yaml` | YAML 配置文件路径（当前目录） |
| `-out` | `output` | 文件导出输出目录 |
| `-format` | `json` | 输出格式：`json` / `csv` |
| `-serve` | (空) | 启动 Prometheus HTTP 服务，值为端口号 |
| `-version` | - | 打印版本信息并退出 |
| `-help` | - | 打印帮助信息并退出 |

## 环境变量

| 环境变量 | 默认值 | 说明 |
|---|---|---|
| `NEWAPI_CONFIG_FILE` | 当前目录 `config.yaml` | 配置文件路径 |
| `NEWAPI_DB_TYPE` | `postgres` | 主数据库类型：`postgres` / `mysql` |
| `NEWAPI_OUTPUT_FORMAT` | `json` | 输出格式 |
| `NEWAPI_POSTGRES_DSN` / `SQL_DSN` | (空) | PostgreSQL DSN |
| `NEWAPI_POSTGRES_HOST` | `localhost` | PostgreSQL 主机 |
| `NEWAPI_POSTGRES_PORT` | `5432` | PostgreSQL 端口 |
| `NEWAPI_POSTGRES_USER` | `root` | PostgreSQL 用户名 |
| `NEWAPI_POSTGRES_PASSWORD` | (空) | PostgreSQL 密码 |
| `NEWAPI_POSTGRES_DATABASE` | `newapi` | PostgreSQL 数据库名 |
| `NEWAPI_POSTGRES_SSLMODE` | `disable` | PostgreSQL SSL 模式 |
| `NEWAPI_MYSQL_HOST` | `localhost` | MySQL 主机地址 |
| `NEWAPI_MYSQL_PORT` | `3306` | MySQL 端口 |
| `NEWAPI_MYSQL_USER` | `root` | MySQL 用户名 |
| `NEWAPI_MYSQL_PASSWORD` | (空) | MySQL 密码 |
| `NEWAPI_MYSQL_DATABASE` | `newapi` | MySQL 数据库名 |
| `NEWAPI_CLICKHOUSE_DSN` / `LOG_SQL_DSN` | (空) | ClickHouse DSN（可选） |
| `NEWAPI_CLICKHOUSE_TABLE` / `LOG_SQL_CLICKHOUSE_TABLE` | `logs` | ClickHouse 日志表名 |
| `NEWAPI_QUOTA_PER_UNIT` | `500000` | 多少 `quota` 换算为 1 个货币单位（用于渠道消费金额） |

## Prometheus 指标

启动 `-serve` 后，访问 `/metrics` 暴露以下指标：

| 指标 | 类型 | 说明 |
|---|---|---|
| `newapi_user_count` | Gauge | 活跃（未删除）用户数 |
| `newapi_total_tokens` | Gauge | quota_data 中 token_used 总和 |
| `newapi_total_requests` | Gauge | quota_data 中 count 总和 |
| `newapi_token_tps` | Gauge | 近 60 秒消耗日志的 token/s（配置 ClickHouse 后） |
| `newapi_channel_token_tps` | Gauge | 近 60 秒各渠道 token/s（`channel_id`；`channel_name` 优先取自主库 `channels` 表，回退 `channel_names` 配置） |
| `newapi_channel_consumption_amount` | Gauge | 各渠道累计消费金额（ClickHouse 消费日志 `SUM(quota) / quota_per_unit`；`channel_id`、`channel_name`） |
| `newapi_log_tokens` | Gauge | ClickHouse 日志 prompt+completion token 总和 |
| `newapi_log_quota` | Gauge | ClickHouse 日志 quota 总和 |

### Prometheus + Grafana

本机 3000 已被 new-api 占用，Grafana 映射到 **3001**；Prometheus 占用 **9090**，exporter 请用 **9091**。

```bash
# 1. 启动 exporter
./bin/newapi-exporter -serve 9091

# 2. 启动 Prometheus + Grafana（使用本机已有镜像）
docker compose up -d
```

| 服务 | 地址 | 说明 |
|---|---|---|
| Exporter | http://localhost:9091/metrics | Prometheus scrape 目标 |
| Prometheus | http://localhost:9090 | 抓取 `host.docker.internal:9091` |
| Grafana | http://localhost:3001 | 账号 `admin` / `admin` |

Dashboard：http://localhost:3001/d/newapi-overview/newapi-overview

![Grafana Dashboard](newapi-grafana-dashboard.png)

![Grafana Dashboard（下半部分）](newapi-grafana-dashboard-bottom.png)

![Grafana Overview](grafana-overview.png)

![渠道 Token TPS](grafana-channel-tps.png)

## 导出文件

文件导出模式会在输出目录生成以下文件：

- `statistics.{format}` - 统计概览（用户数、Token、请求量、TPS）
- `quota_data.{format}` - 配额使用记录
- `tokens.{format}` - API 令牌信息
- `users.{format}` - 用户信息
- `logs.{format}` - ClickHouse 请求日志（配置后）
- `channel_tps.{format}` - 各渠道近 60 秒 TPS（配置 ClickHouse 后）
- `channel_quota.{format}` - 各渠道累计消费金额（配置 ClickHouse 后）

## 开发

```bash
make build              # 编译到 bin/newapi-exporter
make build-linux        # 交叉编译 Linux amd64 + arm64
make build-linux-amd64  # bin/newapi-exporter-linux-amd64
make build-linux-arm64  # bin/newapi-exporter-linux-arm64
make test               # 运行测试
make lint               # 代码检查 (go vet)
make clean              # 清理构建产物和输出目录
```

## 依赖

- `github.com/jackc/pgx/v5` - PostgreSQL 驱动
- `github.com/go-sql-driver/mysql` - MySQL 驱动
- `github.com/ClickHouse/clickhouse-go/v2` - ClickHouse 驱动
- `github.com/prometheus/client_golang` - Prometheus 客户端

## 许可证

[GNU Lesser General Public License v3.0](LICENSE) (LGPL-3.0)
