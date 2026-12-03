variable "dev_url" {
  type    = string
  default = "docker+postgres://ghcr.io/wenerme/dockerfiles/postgres:18.7-r0/dev?search_path=public"
}

# Default: ephemeral Docker PostgreSQL dev container
env "local" {
  dev = var.dev_url

  schema {
    src = "file://main.sql"
  }
}

# Use an already-running local PostgreSQL instance (override via --var dev_url=...)
env "local-pg" {
  dev = "postgres://postgres:postgres@localhost:5432/dev?search_path=public&sslmode=disable"

  schema {
    src = "file://main.sql"
  }
}
