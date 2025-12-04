# Logfire Aspect

**Pydantic Logfire Rust SDK observability integration for Dendritic Nix configurations**

This aspect provides a cross-platform configuration for the [Pydantic Logfire](https://logfire.pydantic.dev) Rust SDK, following the Dendritic pattern where each module configures the same feature (observability) across multiple system types.

## Overview

Logfire is an observability platform from the team behind Pydantic, built on OpenTelemetry. This aspect integrates the Rust SDK across NixOS, macOS (nix-darwin), and Home Manager configurations, enabling consistent observability setup for Rust applications.

### What is configured?

- **NixOS**: System-wide Logfire configuration with environment variables and Rust tooling
- **Darwin (macOS)**: macOS-specific system configuration with Apple SDK frameworks
- **Home Manager**: User-level development environment with shell integration and helper scripts

## Features

- 🔧 **Zero-configuration OpenTelemetry**: Simplified setup compared to raw OpenTelemetry
- 🎯 **Aspect-oriented**: Single file configures observability across all platforms
- 🔐 **Secure token management**: Support for both direct tokens and token files
- 🌍 **Environment-aware**: Different configurations for production, staging, development
- 🛠️ **Development tools**: Integrated dev shells with Rust tooling and Logfire SDK
- 📊 **Structured logging**: Built on tracing, log, and OpenTelemetry standards

## Quick Start

### 1. Enable the Logfire aspect

Add to your flake configuration:

```nix
{
  flake.logfire = {
    enable = true;
    logLevel = "info";
    features = ["default" "json"];
  };
}
```

### 2. Configure for your systems

#### NixOS

```nix
# In your NixOS configuration
{
  services.logfire = {
    enable = true;
    tokenFile = config.age.secrets.logfire-token.path;  # Using agenix
    serviceName = "my-server";
    environment = "production";
  };
}
```

#### macOS (nix-darwin)

```nix
# In your Darwin configuration
{
  services.logfire = {
    enable = true;
    tokenFile = "/Users/you/.secrets/logfire-token";
    serviceName = "my-macbook";
    environment = "development";
  };
}
```

#### Home Manager

```nix
# In your Home Manager configuration
{
  programs.logfire = {
    enable = true;
    tokenFile = "${config.xdg.configHome}/logfire/token";
    serviceName = "${config.home.username}-dev";
    environment = "development";
    shellIntegration = true;
  };
}
```

### 3. Use in your Rust applications

Add Logfire to your `Cargo.toml`:

```toml
[dependencies]
logfire = { version = "0.9.0", features = ["default"] }
tracing = "0.1"
tokio = { version = "1", features = ["full"] }
```

Or use the provided helper script (with Home Manager):

```bash
logfire-init  # Adds dependencies to Cargo.toml
```

Then in your Rust code:

```rust
use logfire;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let logfire = logfire::configure()
        .finish()?;
    
    let _guard = logfire.shutdown_guard();
    
    logfire::info!("Application started");
    
    logfire::span!("process_user", {
        user_id = 123,
        operation = "login"
    });
    
    // Your application logic
    
    Ok(())
}
```

## Configuration Options

### Flake-level Options (`flake.logfire.*`)

These options are shared across all configuration classes:

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `enable` | bool | `false` | Enable Logfire across all systems |
| `version` | string | `"0.9.0"` | Version of the logfire crate |
| `logLevel` | string | `"info"` | Log level in env_filter format |
| `endpoint` | string | `"https://logfire-api.pydantic.dev"` | Logfire API endpoint |
| `sendToLogfire` | bool | `true` | Send telemetry to Logfire platform |
| `consoleOutput` | bool | `true` | Also output logs to console |
| `consoleFormat` | enum | `"pretty"` | Console format: `pretty`, `json`, `compact` |
| `features` | list | `["default"]` | Cargo features to enable |

### NixOS Options (`services.logfire.*`)

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `enable` | bool | `false` | Enable Logfire on NixOS |
| `token` | string? | `null` | Authentication token (prefer tokenFile) |
| `tokenFile` | path? | `null` | Path to token file |
| `serviceName` | string? | hostname | Service identifier |
| `serviceVersion` | string? | `null` | Service version |
| `environment` | string? | `null` | Environment name |
| `extraConfig` | attrs | `{}` | Extra OTEL env vars |

### Darwin Options (`services.logfire.*`)

Same as NixOS, with macOS-specific SDK frameworks included.

### Home Manager Options (`programs.logfire.*`)

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `enable` | bool | `false` | Enable Logfire for user |
| `token` | string? | `null` | Authentication token |
| `tokenFile` | path? | `null` | Path to token file |
| `serviceName` | string? | `"${username}-dev"` | Service identifier |
| `serviceVersion` | string? | `null` | Service version |
| `environment` | string | `"development"` | Environment name |
| `extraConfig` | attrs | `{}` | Extra OTEL env vars |
| `shellIntegration` | bool | `true` | Enable shell aliases |

## Advanced Usage

### Log Levels

The `logLevel` option uses the `env_filter` format:

```nix
# Global info level
logLevel = "info";

# Global debug level
logLevel = "debug";

# Per-crate control
logLevel = "warn,my_crate=debug";

# Module-specific control
logLevel = "info,my_crate::network=trace";
```

### Features

Available Cargo features:

- `default`: Standard features
- `json`: JSON serialization support with serde
- `http`: HTTP instrumentation
- `tonic`: gRPC support via tonic

Example:

```nix
flake.logfire.features = ["default" "json" "http"];
```

### Custom OpenTelemetry Configuration

```nix
services.logfire = {
  enable = true;
  extraConfig = {
    OTEL_EXPORTER_OTLP_TIMEOUT = "10000";
    OTEL_EXPORTER_OTLP_COMPRESSION = "gzip";
    OTEL_EXPORTER_OTLP_HEADERS = "x-custom-header=value";
  };
};
```

### Development Mode

Disable sending to Logfire while developing:

```nix
flake.logfire.sendToLogfire = false;
```

Or per-command (with Home Manager shell integration):

```bash
logfire-test  # Runs cargo test without sending to Logfire
```

### Multiple Environments

Configure different tokens per environment:

```nix
# production-host.nix
services.logfire = {
  enable = true;
  tokenFile = config.age.secrets.logfire-prod-token.path;
  environment = "production";
  logLevel = "warn";
};

# staging-host.nix
services.logfire = {
  enable = true;
  tokenFile = config.age.secrets.logfire-staging-token.path;
  environment = "staging";
  logLevel = "info";
};

# development (Home Manager)
programs.logfire = {
  enable = true;
  tokenFile = "${config.xdg.configHome}/logfire/dev-token";
  environment = "development";
  logLevel = "debug";
};
```

## Development Shell

The aspect provides a pre-configured development shell:

```bash
nix develop .#logfire
```

This shell includes:
- Rust toolchain (rustc, cargo)
- Development tools (rust-analyzer, rustfmt, clippy)
- Build dependencies (pkg-config, openssl)
- Logfire SDK configuration
- Platform-specific frameworks (macOS)

## Integration Examples

### With Axum Web Framework

```rust
use axum::{routing::get, Router};
use logfire;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let logfire = logfire::configure().finish()?;
    let _guard = logfire.shutdown_guard();
    
    logfire::info!("Starting web server");
    
    let app = Router::new()
        .route("/", get(|| async { "Hello, World!" }));
    
    let listener = tokio::net::TcpListener::bind("0.0.0.0:3000").await?;
    
    logfire::span!("server_listening", { port = 3000 });
    
    axum::serve(listener, app).await?;
    
    Ok(())
}
```

### With Custom Metrics

```rust
use logfire;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let logfire = logfire::configure().finish()?;
    let _guard = logfire.shutdown_guard();
    
    // Counter metric
    let counter = logfire::u64_counter("requests_total")
        .with_description("Total number of requests")
        .init();
    
    counter.add(1, &[]);
    
    // Histogram metric
    let histogram = logfire::f64_histogram("request_duration_seconds")
        .with_description("Request duration in seconds")
        .init();
    
    histogram.record(0.123, &[]);
    
    Ok(())
}
```

### With Structured Logging

```rust
use logfire;
use tracing::instrument;

#[instrument(skip(user_id))]
async fn process_user(user_id: u64) -> Result<(), String> {
    logfire::info!(
        user_id = user_id,
        "Processing user"
    );
    
    logfire::span!("database_query", {
        query_type = "select",
        table = "users"
    });
    
    // Process user...
    
    logfire::debug!(
        user_id = user_id,
        status = "completed",
        "User processing complete"
    );
    
    Ok(())
}
```

## Security Considerations

### Token Management

**❌ Don't:**
```nix
services.logfire.token = "lf-abc123...";  # Hardcoded in Nix store
```

**✅ Do:**
```nix
# Use agenix or sops-nix
services.logfire.tokenFile = config.age.secrets.logfire-token.path;

# Or reference external file
services.logfire.tokenFile = "/run/secrets/logfire-token";
```

### Environment Variables

Tokens are set via environment variables. Ensure your system is properly secured:

1. Use file-based tokens with proper permissions
2. Use secrets management (agenix, sops-nix)
3. Rotate tokens regularly
4. Use different tokens per environment

## Troubleshooting

### Token not found

```bash
# Check if LOGFIRE_TOKEN is set
echo $LOGFIRE_TOKEN

# Check token file permissions
ls -l /path/to/token-file
```

### No data in Logfire

1. Check `LOGFIRE_SEND_TO_LOGFIRE` is not set to `false`
2. Verify token is correct
3. Check network connectivity to endpoint
4. Increase log level: `RUST_LOG=debug`

### Build errors on macOS

Ensure Apple SDK frameworks are available:

```nix
services.logfire.enable = true;  # Automatically includes frameworks
```

### Compilation issues

```bash
# Verify Rust toolchain
rustc --version

# Check dependencies
cargo check

# Clean and rebuild
cargo clean && cargo build
```

## Architecture

This aspect follows the Dendritic pattern:

```
logfire.nix
├── Flake-level options (shared configuration)
├── flake.modules.nixos.logfire (Linux systems)
├── flake.modules.darwin.logfire (macOS systems)
├── flake.modules.homeManager.logfire (User environments)
└── perSystem (Development shells and packages)
```

### Value Communication

Values are shared between configuration classes using:
- Let bindings at the module level
- Flake-level options (`flake.logfire.*`)
- No `specialArgs` needed

### Feature Closure

Everything needed for Logfire observability is in this single file:
- System configurations
- User configurations
- Development tools
- Documentation

## Related Resources

- [Pydantic Logfire Documentation](https://logfire.pydantic.dev)
- [Logfire Rust SDK GitHub](https://github.com/pydantic/logfire-rust)
- [Logfire Rust SDK Docs](https://docs.rs/logfire)
- [OpenTelemetry Rust](https://github.com/open-telemetry/opentelemetry-rust)
- [Dendritic Pattern](https://github.com/mightyiam/dendritic)
- [Dendrix Community](https://github.com/vic/dendrix)

## Contributing

To enhance this aspect:

1. Add new configuration options at the flake level
2. Update all configuration classes (nixos, darwin, homeManager)
3. Maintain feature closure
4. Update documentation
5. Test across platforms

## License

This aspect follows the project's license. The Logfire Rust SDK is MIT licensed.

## Changelog

### v1.0.0 (Initial)
- NixOS configuration support
- macOS (nix-darwin) configuration support
- Home Manager configuration support
- Development shell with Rust tooling
- Helper scripts for initialization
- Comprehensive documentation