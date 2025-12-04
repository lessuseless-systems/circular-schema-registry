# Logfire aspect - Pydantic Logfire Rust SDK observability integration
#
# This module configures Logfire across different system types (NixOS, Darwin, Home Manager)
# following the Dendritic pattern where each file is a flake-parts module.
#
# Usage:
#   1. Set LOGFIRE_TOKEN environment variable or configure it in the module
#   2. Include this aspect in your system configurations
#   3. Use logfire macros in your Rust applications
#
# Example Rust code:
#   use logfire;
#
#   fn main() -> Result<(), Box<dyn std::error::Error>> {
#       let logfire = logfire::configure().finish()?;
#       let _guard = logfire.shutdown_guard();
#
#       logfire::info!("Application started");
#       logfire::span!("processing", { user_id = 123 });
#
#       Ok(())
#   }

{
  inputs,
  config,
  lib,
  ...
}:

let
  inherit (lib)
    mkOption
    mkEnableOption
    mkIf
    types
    optionalAttrs
    ;

  # Shared configuration options at flake-parts level
  cfg =
    config.flake.logfire or {
      enable = false;
      version = "0.9.0";
      logLevel = "info";
      endpoint = "https://logfire-api.pydantic.dev";
      sendToLogfire = true;
      consoleOutput = true;
      consoleFormat = "pretty";
    };

  # Generate Cargo.toml dependency snippet
  cargoTomlDependency = features: ''
    logfire = { version = "${cfg.version}", features = ${builtins.toJSON features} }
    tracing = "0.1"
    tokio = { version = "1", features = ["full"] }
  '';

  # Generate environment variables for runtime
  makeEnvVars =
    {
      token ? null,
      serviceName ? null,
      serviceVersion ? null,
      environment ? null,
      extraConfig ? { },
    }:
    {
      RUST_LOG = cfg.logLevel;
    }
    // optionalAttrs (token != null) {
      LOGFIRE_TOKEN = token;
    }
    // optionalAttrs (serviceName != null) {
      OTEL_SERVICE_NAME = serviceName;
    }
    // optionalAttrs (serviceVersion != null) {
      OTEL_SERVICE_VERSION = serviceVersion;
    }
    // optionalAttrs (environment != null) {
      OTEL_RESOURCE_ATTRIBUTES = "deployment.environment=${environment}";
    }
    // optionalAttrs (!cfg.sendToLogfire) {
      LOGFIRE_SEND_TO_LOGFIRE = "false";
    }
    // optionalAttrs (cfg.endpoint != "https://logfire-api.pydantic.dev") {
      LOGFIRE_BASE_URL = cfg.endpoint;
    }
    // extraConfig;

in
{
  # Flake-level options for shared configuration
  options.flake.logfire = {
    enable = mkEnableOption "Pydantic Logfire Rust SDK observability" // {
      default = false;
    };

    version = mkOption {
      type = types.str;
      default = "0.9.0";
      description = "Version of the logfire crate to use";
    };

    logLevel = mkOption {
      type = types.str;
      default = "info";
      example = "debug,my_crate=trace";
      description = ''
        Log level configuration in env_filter format.
        Examples:
          - "info" - log info and above for all targets
          - "debug" - log debug and above for all targets
          - "my_crate=trace" - trace logs for my_crate, info for others
          - "warn,my_crate::module=debug" - warn globally, debug for specific module
      '';
    };

    endpoint = mkOption {
      type = types.str;
      default = "https://logfire-api.pydantic.dev";
      description = "Logfire API endpoint URL";
    };

    sendToLogfire = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to send telemetry data to Logfire platform";
    };

    consoleOutput = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to also output logs to console";
    };

    consoleFormat = mkOption {
      type = types.enum [
        "pretty"
        "json"
        "compact"
      ];
      default = "pretty";
      description = "Format for console output";
    };

    features = mkOption {
      type = types.listOf types.str;
      default = [ "default" ];
      example = [
        "default"
        "json"
        "http"
      ];
      description = ''
        Cargo features to enable for the logfire crate.
        Available features:
          - default: Standard features
          - json: JSON serialization support
          - http: HTTP instrumentation
          - tonic: gRPC support
      '';
    };
  };

  config = mkIf cfg.enable {
    # NixOS configuration
    flake.modules.nixos.logfire =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      {
        options.services.logfire = {
          enable = mkEnableOption "Logfire observability on NixOS";

          token = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Logfire authentication token (consider using tokenFile instead)";
          };

          tokenFile = mkOption {
            type = types.nullOr types.path;
            default = null;
            description = "Path to file containing Logfire authentication token";
          };

          serviceName = mkOption {
            type = types.nullOr types.str;
            default = config.networking.hostName or null;
            description = "Service name to identify this host in Logfire";
          };

          serviceVersion = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Service version to report to Logfire";
          };

          environment = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "production";
            description = "Environment name (e.g., production, staging, development)";
          };

          extraConfig = mkOption {
            type = types.attrs;
            default = { };
            description = "Extra OpenTelemetry configuration as environment variables";
          };
        };

        config = mkIf config.services.logfire.enable {
          # Set up system-wide environment variables
          environment.variables = makeEnvVars {
            inherit (config.services.logfire)
              token
              serviceName
              serviceVersion
              environment
              extraConfig
              ;
          };

          # Make common Rust build tools available
          environment.systemPackages = with pkgs; [
            rustc
            cargo
            pkg-config
            openssl
          ];

          assertions = [
            {
              assertion =
                (config.services.logfire.token != null)
                || (config.services.logfire.tokenFile != null)
                || (!config.services.logfire.enable);
              message = "Either services.logfire.token or services.logfire.tokenFile must be set";
            }
          ];
        };
      };

    # Darwin (macOS) configuration
    flake.modules.darwin.logfire =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      {
        options.services.logfire = {
          enable = mkEnableOption "Logfire observability on macOS";

          token = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Logfire authentication token (consider using tokenFile instead)";
          };

          tokenFile = mkOption {
            type = types.nullOr types.path;
            default = null;
            description = "Path to file containing Logfire authentication token";
          };

          serviceName = mkOption {
            type = types.nullOr types.str;
            default = config.networking.hostName or null;
            description = "Service name to identify this host in Logfire";
          };

          serviceVersion = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Service version to report to Logfire";
          };

          environment = mkOption {
            type = types.nullOr types.str;
            default = null;
            example = "production";
            description = "Environment name (e.g., production, staging, development)";
          };

          extraConfig = mkOption {
            type = types.attrs;
            default = { };
            description = "Extra OpenTelemetry configuration as environment variables";
          };
        };

        config = mkIf config.services.logfire.enable {
          # Set up system-wide environment variables for macOS
          environment.variables = makeEnvVars {
            inherit (config.services.logfire)
              token
              serviceName
              serviceVersion
              environment
              extraConfig
              ;
          };

          # Make common Rust build tools available
          environment.systemPackages =
            with pkgs;
            [
              rustc
              cargo
              pkg-config
              openssl
            ]
            ++ lib.optionals pkgs.stdenv.isDarwin [
              pkgs.darwin.apple_sdk.frameworks.Security
              pkgs.darwin.apple_sdk.frameworks.SystemConfiguration
            ];

          assertions = [
            {
              assertion =
                (config.services.logfire.token != null)
                || (config.services.logfire.tokenFile != null)
                || (!config.services.logfire.enable);
              message = "Either services.logfire.token or services.logfire.tokenFile must be set";
            }
          ];
        };
      };

    # Home Manager configuration
    flake.modules.homeManager.logfire =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      {
        options.programs.logfire = {
          enable = mkEnableOption "Logfire observability for user environment";

          token = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Logfire authentication token (consider using tokenFile instead)";
          };

          tokenFile = mkOption {
            type = types.nullOr types.path;
            default = null;
            description = "Path to file containing Logfire authentication token";
          };

          serviceName = mkOption {
            type = types.nullOr types.str;
            default = "${config.home.username}-dev";
            description = "Service name to identify user applications in Logfire";
          };

          serviceVersion = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Service version to report to Logfire";
          };

          environment = mkOption {
            type = types.str;
            default = "development";
            example = "development";
            description = "Environment name for user development";
          };

          extraConfig = mkOption {
            type = types.attrs;
            default = { };
            description = "Extra OpenTelemetry configuration as environment variables";
          };

          shellIntegration = mkOption {
            type = types.bool;
            default = true;
            description = "Enable shell integration with environment variables";
          };
        };

        config = mkIf config.programs.logfire.enable {
          # Set up user environment variables
          home.sessionVariables = makeEnvVars {
            inherit (config.programs.logfire)
              token
              serviceName
              serviceVersion
              environment
              extraConfig
              ;
          };

          # Make Rust development tools available in user environment
          home.packages = with pkgs; [
            rustc
            cargo
            rust-analyzer
            rustfmt
            clippy
            pkg-config
            openssl
          ];

          # Add shell aliases for common Logfire operations
          home.shellAliases = mkIf config.programs.logfire.shellIntegration {
            logfire-test = "LOGFIRE_SEND_TO_LOGFIRE=false cargo test";
            logfire-run = "cargo run";
            logfire-check = "cargo check";
          };

          # Create a helper script for generating logfire config in projects
          home.file.".local/bin/logfire-init" = {
            executable = true;
            text = ''
              #!/usr/bin/env bash
              # Initialize Logfire in a Rust project

              cat >> Cargo.toml <<EOF

              # Logfire observability
              ${cargoTomlDependency config.flake.logfire.features}
              EOF

              echo "Logfire dependencies added to Cargo.toml"
              echo "Configure with: logfire::configure().finish()?"
            '';
          };

          assertions = [
            {
              assertion = (config.programs.logfire.token != null) || (config.programs.logfire.tokenFile != null);
              message = "Either programs.logfire.token or programs.logfire.tokenFile must be set";
            }
          ];
        };
      };
  };

  # Per-system configuration (packages, devShells, etc.)
  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    mkIf cfg.enable {
      # Provide a development shell with Logfire tooling
      devShells.logfire = pkgs.mkShell {
        name = "logfire-dev";

        buildInputs =
          with pkgs;
          [
            rustc
            cargo
            rust-analyzer
            rustfmt
            clippy
            pkg-config
            openssl
          ]
          ++ lib.optionals pkgs.stdenv.isDarwin [
            pkgs.darwin.apple_sdk.frameworks.Security
            pkgs.darwin.apple_sdk.frameworks.SystemConfiguration
          ];

        shellHook = ''
          echo "Logfire Rust SDK Development Environment"
          echo "========================================="
          echo "Version: ${cfg.version}"
          echo "Features: ${lib.concatStringsSep ", " cfg.features}"
          echo ""
          echo "Environment:"
          echo "  RUST_LOG=${cfg.logLevel}"
          echo "  Endpoint: ${cfg.endpoint}"
          echo ""
          echo "Usage:"
          echo "  cargo add logfire --features ${lib.concatStringsSep "," cfg.features}"
          echo "  logfire::configure().finish()?"
          echo ""
          ${lib.optionalString (!cfg.sendToLogfire) ''
            echo "⚠️  LOGFIRE_SEND_TO_LOGFIRE is disabled (development mode)"
            echo ""
          ''}
        '';

        RUST_LOG = cfg.logLevel;
        LOGFIRE_SEND_TO_LOGFIRE = if cfg.sendToLogfire then "true" else "false";
        LOGFIRE_BASE_URL = cfg.endpoint;
      };

      # Provide example packages/templates
      packages.logfire-example = pkgs.rustPlatform.buildRustPackage {
        pname = "logfire-example";
        version = "0.1.0";

        src = pkgs.writeTextDir "dummy" "";

        cargoLock.lockFile = pkgs.writeText "Cargo.lock" "";

        meta = with lib; {
          description = "Example application using Logfire Rust SDK";
          license = licenses.mit;
        };
      };
    };
}
