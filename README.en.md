# newapi_exporter

Prometheus metrics exporter for new-api data.

Reads users / tokens / quota_data from PostgreSQL (or MySQL). Request logs may be read from ClickHouse. SQLite is not supported.

## Features

- **Prometheus Metrics Export**: Exports database data as metrics consumable by Prometheus
- **Multi-format Support**: JSON and CSV file export
- **Statistics Query**: User count, token usage, request count, and optional ClickHouse log stats
- **HTTP Service**: Built-in HTTP server for Prometheus to scrape metrics
- **Configuration Management**: YAML config file (default `./config.yaml`) plus environment variables (`SQL_DSN` / `LOG_SQL_DSN` compatible with new-api)

## Technology Stack

- Go
- Prometheus Client
- PostgreSQL / MySQL
- ClickHouse (optional, logs)

## Quick Start

```bash
make build
make build-linux   # Linux amd64 + arm64 -> bin/newapi-exporter-linux-{amd64,arm64}
./bin/newapi-exporter -out output -format json
./bin/newapi-exporter -serve 9090
```

### Configuration

```yaml
db_type: postgres
postgres_host: localhost
postgres_port: "5432"
postgres_user: root
postgres_password: "123456"
postgres_database: newapi
postgres_sslmode: disable
clickhouse_dsn: clickhouse://default:@localhost:9000/newapi_audit
clickhouse_table: logs
quota_per_unit: 500000  # quota units per 1 currency unit (default 500000)
output_format: json
```

`SQL_DSN` and `LOG_SQL_DSN` from new-api are also accepted.

Open `config-generator.html` in a browser to build and download a `config.yaml` from a form (single offline HTML file, no dependencies).

## Data Model

### Users / Tokens / Quota Data

Primary database tables.

### Logs

ClickHouse consume logs (`prompt_tokens`, `completion_tokens`, `quota`, ...).

### Statistics

- Active user count
- Total tokens / requests from `quota_data`
- Optional token TPS / per-channel TPS / tokens / quota from ClickHouse
- Per-channel cumulative consumption amount (`newapi_channel_consumption_amount`, shown as a bar gauge in Grafana)

## Screenshots

![Grafana Dashboard](newapi-grafana-dashboard.png)

![Grafana Dashboard (bottom)](newapi-grafana-dashboard-bottom.png)

![Grafana Overview](grafana-overview.png)

![Channel Token TPS](grafana-channel-tps.png)

## License

[GNU Lesser General Public License v3.0](LICENSE) (LGPL-3.0)
