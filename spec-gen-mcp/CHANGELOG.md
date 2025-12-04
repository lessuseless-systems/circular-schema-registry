# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial Logfire aspect module for Pydantic Logfire Rust SDK integration
- Cross-platform support for NixOS, macOS (nix-darwin), and Home Manager
- Dendritic pattern implementation with flake-parts
- Comprehensive documentation in `modules/logfire.md`
- Example Rust application demonstrating Logfire usage
- Example flake configuration showing all integration patterns
- Development shell with Rust tooling and Logfire SDK
- Shell integration with helpful aliases for Home Manager
- Helper script (`logfire-init`) for project initialization
- Secure token management via tokenFile option
- Environment-aware configurations (production, staging, development)
- Support for custom OpenTelemetry configuration
- Automatic environment variable setup
- Per-system development shells
- Complete examples directory with usage patterns

### Configuration Options
- Flake-level options for shared configuration
- NixOS module with system-wide settings
- Darwin module with macOS-specific framework support
- Home Manager module with user-level development tools
- Configurable log levels using env_filter format
- Cargo feature selection (default, json, http, tonic)
- Console output formatting (pretty, json, compact)
- Service name and version tracking
- Environment labeling support

### Documentation
- Main project README with quick start guide
- Comprehensive Logfire aspect documentation
- Examples README with multiple scenarios
- Inline code documentation and comments
- Architecture explanation following Dendritic pattern
- Security considerations and best practices
- Troubleshooting guide
- Integration examples (Axum, database operations, custom tracing)

### Examples
- Complete Rust application with:
  - Basic logging at all levels
  - Structured logging with key-value pairs
  - Span creation and nested spans
  - Error tracking and handling
  - Metrics collection (counters, histograms, gauges)
- Full flake configuration examples for:
  - NixOS systems
  - macOS (Darwin) systems
  - Home Manager (standalone and integrated)
  - Multi-environment setups
- Development environment configurations
- Production deployment patterns
- Secrets management examples (agenix integration)

### Features
- Zero-configuration OpenTelemetry setup
- Aspect-oriented configuration (single file, multiple platforms)
- Automatic Rust toolchain provisioning
- Platform-specific SDK frameworks (macOS Security, SystemConfiguration)
- Development mode with local-only logging
- Integration with standard Rust tooling (cargo, rustfmt, clippy, rust-analyzer)
- Compatible with flake-parts module system
- Auto-import via import-tree
- No specialArgs needed (pure Dendritic pattern)

### Dependencies
- flake-parts for module system
- import-tree for automatic module loading
- nixpkgs for package management
- Logfire Rust SDK v0.9.0
- OpenTelemetry ecosystem (tracing, log crates)

## [1.0.0] - 2025-01-XX (Planned)

### Target for Initial Release
- Stable Logfire aspect API
- Tested across NixOS, Darwin, and Home Manager
- Complete documentation
- Production-ready examples
- Community feedback incorporated

## Contributing

Please see CONTRIBUTING.md for information on how to contribute to this project.

## License

This project is licensed under the Apache License 2.0. See LICENSE file for details.

---

**Note**: This is a Dendritic Nix module collection. Each aspect is self-contained and can be used independently. Changes to one aspect should not affect others unless explicitly documented.