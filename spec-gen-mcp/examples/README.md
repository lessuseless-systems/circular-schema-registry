# Logfire Examples

This directory contains examples demonstrating how to use the Logfire aspect from spec-gen-mcp in your Nix configurations and Rust applications.

## Contents

- [`flake-example.nix`](flake-example.nix) - Complete flake example showing all configuration options
- [`rust-app/`](rust-app/) - Example Rust application using Logfire SDK

## Quick Start

### 1. Using the Aspect in Your Flake

Copy the relevant parts from `flake-example.nix` to your project:

```nix
{
  inputs.spec-gen-mcp.url = "github:lessuseless-systems/spec-gen-mcp";
  
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } {
    imports = [ inputs.spec-gen-mcp.flakeModules.logfire ];
    
    flake.logfire.enable = true;
  };
}
```

### 2. NixOS Configuration

```nix
{
  imports = [ inputs.spec-gen-mcp.nixosModules.logfire ];
  
  services.logfire = {
    enable = true;
    tokenFile = "/run/secrets/logfire-token";
    serviceName = "my-server";
    environment = "production";
  };
}
```

### 3. macOS (Darwin) Configuration

```nix
{
  imports = [ inputs.spec-gen-mcp.darwinModules.logfire ];
  
  services.logfire = {
    enable = true;
    tokenFile = "/Users/you/.secrets/logfire-token";
    serviceName = "my-mac";
    environment = "development";
  };
}
```

### 4. Home Manager Configuration

```nix
{
  imports = [ inputs.spec-gen-mcp.homeManagerModules.logfire ];
  
  programs.logfire = {
    enable = true;
    tokenFile = "${config.xdg.configHome}/logfire/token";
    environment = "development";
  };
}
```

## Rust Application Example

The [`rust-app/`](rust-app/) directory contains a complete example application demonstrating:

- Basic logging at different levels
- Structured logging with key-value pairs
- Using spans to track operations
- Nested spans for hierarchical operations
- Error tracking and handling
- Metrics collection (counters, histograms, gauges)

### Running the Example

```bash
# Enter the example directory
cd rust-app

# Set your Logfire token
export LOGFIRE_TOKEN="your-token-here"

# Build and run
cargo build
cargo run

# Or use the development shell from spec-gen-mcp
nix develop github:lessuseless-systems/spec-gen-mcp#logfire
cargo run
```

### Example Code Snippets

#### Basic Logging

```rust
use logfire;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let logfire = logfire::configure().finish()?;
    let _guard = logfire.shutdown_guard();
    
    logfire::info!("Application started");
    logfire::debug!("Debug information");
    logfire::warn!("Warning message");
    
    Ok(())
}
```

#### Structured Logging

```rust
logfire::info!(
    user_id = 12345,
    username = "alice",
    action = "login",
    "User action recorded"
);
```

#### Using Spans

```rust
async fn process_data() {
    let _span = logfire::span!("process_data", {
        operation = "data_processing",
        batch_size = 100
    });
    
    // Your processing logic
    logfire::info!("Processing complete");
}
```

#### Metrics

```rust
// Counter
let counter = logfire::u64_counter("requests_total")
    .with_description("Total requests")
    .init();
counter.add(1, &[]);

// Histogram
let histogram = logfire::f64_histogram("response_time_seconds")
    .with_description("Response time")
    .init();
histogram.record(0.123, &[]);

// Gauge
let gauge = logfire::u64_gauge("active_connections")
    .with_description("Active connections")
    .init();
gauge.record(42, &[]);
```

## Configuration Scenarios

### Development Environment

For local development, disable sending to Logfire:

```nix
flake.logfire.sendToLogfire = false;
```

Or set via environment:

```bash
export LOGFIRE_SEND_TO_LOGFIRE=false
cargo run
```

### Production Environment

Use secure token management:

```nix
# With agenix
services.logfire = {
  enable = true;
  tokenFile = config.age.secrets.logfire-token.path;
  environment = "production";
  logLevel = "warn";
};

# Define the secret
age.secrets.logfire-token = {
  file = ./secrets/logfire-token.age;
  mode = "0400";
};
```

### Staging Environment

```nix
services.logfire = {
  enable = true;
  tokenFile = "/run/secrets/logfire-staging-token";
  serviceName = "my-app-staging";
  environment = "staging";
  logLevel = "info";
};
```

### Multi-Environment Setup

```nix
# lib/logfire-config.nix
{ environment, tokenPath }:
{
  services.logfire = {
    enable = true;
    tokenFile = tokenPath;
    serviceName = "my-app-${environment}";
    environment = environment;
    logLevel = if environment == "production" then "warn" else "info";
  };
}

# hosts/production.nix
{ ... }:
{
  imports = [
    (import ../lib/logfire-config.nix {
      environment = "production";
      tokenPath = "/run/secrets/logfire-prod-token";
    })
  ];
}

# hosts/staging.nix
{ ... }:
{
  imports = [
    (import ../lib/logfire-config.nix {
      environment = "staging";
      tokenPath = "/run/secrets/logfire-staging-token";
    })
  ];
}
```

## Advanced Examples

### With Web Framework (Axum)

```rust
use axum::{routing::get, Router};
use logfire;

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let logfire = logfire::configure().finish()?;
    let _guard = logfire.shutdown_guard();
    
    logfire::info!("Starting web server");
    
    let app = Router::new()
        .route("/", get(handler));
    
    let listener = tokio::net::TcpListener::bind("0.0.0.0:3000").await?;
    logfire::info!(port = 3000, "Server listening");
    
    axum::serve(listener, app).await?;
    Ok(())
}

async fn handler() -> &'static str {
    let _span = logfire::span!("handle_request", {
        endpoint = "/"
    });
    
    logfire::info!("Handling root request");
    "Hello, World!"
}
```

### With Database Operations

```rust
use logfire;

async fn fetch_user(user_id: u64) -> Result<User, Error> {
    let _span = logfire::span!("fetch_user", {
        user_id = user_id,
        operation = "database_query"
    });
    
    logfire::debug!("Querying database");
    
    let user = query_database(user_id).await?;
    
    logfire::info!(
        user_id = user_id,
        username = %user.name,
        "User fetched successfully"
    );
    
    Ok(user)
}
```

### Custom Tracing Integration

```rust
use tracing::instrument;
use logfire;

#[instrument(skip(data))]
async fn process_with_tracing(data: Vec<u8>) -> Result<(), Error> {
    logfire::info!(data_size = data.len(), "Processing data");
    
    // Process data
    
    logfire::info!("Processing complete");
    Ok(())
}
```

## Environment Variables

The aspect configures these environment variables automatically:

| Variable | Description | Default |
|----------|-------------|---------|
| `LOGFIRE_TOKEN` | Authentication token | (required) |
| `RUST_LOG` | Log level filter | `info` |
| `LOGFIRE_SEND_TO_LOGFIRE` | Enable sending | `true` |
| `LOGFIRE_BASE_URL` | API endpoint | `https://logfire-api.pydantic.dev` |
| `OTEL_SERVICE_NAME` | Service identifier | hostname |
| `OTEL_SERVICE_VERSION` | Service version | (optional) |
| `OTEL_RESOURCE_ATTRIBUTES` | Additional attributes | (optional) |

## Shell Aliases (Home Manager)

When `shellIntegration = true`, these aliases are available:

```bash
logfire-test   # Run tests without sending to Logfire
logfire-run    # Run with Logfire enabled
logfire-check  # Check code with cargo check
logfire-init   # Initialize Logfire in current project
```

## Testing

### Unit Tests

```rust
#[cfg(test)]
mod tests {
    use logfire;

    #[test]
    fn test_with_logfire() {
        // Logfire automatically disabled in tests when
        // LOGFIRE_SEND_TO_LOGFIRE=false
        let logfire = logfire::configure().finish().unwrap();
        let _guard = logfire.shutdown_guard();
        
        logfire::info!("Running test");
        
        // Your test logic
        assert_eq!(2 + 2, 4);
    }
}
```

Run tests without sending to Logfire:

```bash
LOGFIRE_SEND_TO_LOGFIRE=false cargo test

# Or with Home Manager alias
logfire-test
```

## Troubleshooting

### Token Issues

```bash
# Verify token is set
echo $LOGFIRE_TOKEN

# Check token file exists and is readable
cat /path/to/token-file

# Test with explicit token
LOGFIRE_TOKEN=your-token cargo run
```

### Network Issues

```bash
# Check endpoint connectivity
curl -v https://logfire-api.pydantic.dev

# Use debug logging
RUST_LOG=debug cargo run
```

### Build Issues

```bash
# Verify Rust toolchain
rustc --version
cargo --version

# Clean build
cargo clean
cargo build

# Check dependencies
cargo tree
```

## Additional Resources

- [Logfire Documentation](https://logfire.pydantic.dev)
- [Logfire Rust SDK](https://github.com/pydantic/logfire-rust)
- [Rust SDK API Docs](https://docs.rs/logfire)
- [OpenTelemetry Rust](https://github.com/open-telemetry/opentelemetry-rust)
- [Dendritic Pattern](https://github.com/mightyiam/dendritic)

## Contributing

To improve these examples:

1. Test the examples on your system
2. Report issues or suggest improvements
3. Submit pull requests with enhancements
4. Share your own usage patterns

## License

These examples are provided under the same license as the spec-gen-mcp project (Apache 2.0).