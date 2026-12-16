+++
kind = "added"
packages = ["experimental/betterdb"]
+++
A new experimental `betterdb` package runs BetterDB Monitor 0.59.0, which monitors the Valkey that its `redis` dependency names, on the free Community tier with no license. It works with the `valkey` package in standalone and Sentinel mode; against a Sentinel valkey it registers and polls the primary and each replica. It needs `authSecret` and `encryptionKey` secrets, and keeps its users and metric history in a PostgreSQL `database` by default (`storageType = "memory"` keeps them in memory instead). Telemetry, the CVE feeds, sign-in through betterdb.com, and OTLP ingest are off by default, and the UI is routed only when `ingress.host` is set, because the first person to register becomes its owner. With a `prometheus` dependency it adds a ServiceMonitor and alerts for a BetterDB that is down, a connection it cannot poll, and a Valkey it never reached.
