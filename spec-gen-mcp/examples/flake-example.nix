# Example flake showing how to use the Logfire aspect from spec-gen-mcp
#
# This demonstrates:
# - Importing the Logfire aspect
# - Configuring it at the flake level
# - Using it in NixOS, Darwin, and Home Manager configurations
# - Setting up development environments
#
# Usage:
#   1. Copy this to your project as flake.nix
#   2. Run: nix flake update
#   3. Configure your systems to use the Logfire modules
#   4. Run: nix build .#nixosConfigurations.my-server.config.system.build.toplevel

{
  description = "Example project using Logfire aspect from spec-gen-mcp";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    systems.url = "github:nix-systems/default";

    # Import the spec-gen-mcp flake containing the Logfire aspect
    spec-gen-mcp.url = "github:lessuseless-systems/spec-gen-mcp";
    # For local development, use:
    # spec-gen-mcp.url = "path:../spec-gen-mcp";

    # Optional: nix-darwin for macOS support
    nix-darwin.url = "github:LnL7/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    # Optional: Home Manager for user-level configuration
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Optional: agenix for secrets management
    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      flake-parts,
      systems,
      spec-gen-mcp,
      nix-darwin,
      home-manager,
      agenix,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import systems;

      imports = [
        # Import the Logfire aspect
        # This makes flake.logfire options available and provides
        # nixosModules, darwinModules, and homeManagerModules
        inputs.spec-gen-mcp.flakeModules.logfire
      ];

      # Flake-level Logfire configuration
      # These settings are shared across all systems
      flake.logfire = {
        enable = true;
        version = "0.9.0";
        logLevel = "info,my_app=debug";
        endpoint = "https://logfire-api.pydantic.dev";
        sendToLogfire = true;
        consoleOutput = true;
        consoleFormat = "pretty";
        features = [
          "default"
          "json"
        ];
      };

      # Per-system configuration
      perSystem =
        {
          config,
          self',
          inputs',
          pkgs,
          system,
          ...
        }:
        {
          # Development shell with Logfire tooling
          devShells.default = pkgs.mkShell {
            name = "my-project-dev";

            buildInputs = with pkgs; [
              rustc
              cargo
              rust-analyzer
              rustfmt
              clippy
              pkg-config
              openssl
            ];

            shellHook = ''
              echo "🔥 Logfire Development Environment"
              echo "=================================="
              echo "Logfire SDK version: 0.9.0"
              echo "Log level: info,my_app=debug"
              echo ""
              echo "Quick start:"
              echo "  cargo new my-app"
              echo "  cd my-app"
              echo "  cargo add logfire tokio tracing"
              echo ""
              echo "Set LOGFIRE_TOKEN to enable:"
              echo "  export LOGFIRE_TOKEN=your-token-here"
            '';

            # Environment variables for development
            RUST_LOG = "info,my_app=debug";
            LOGFIRE_SEND_TO_LOGFIRE = "false"; # Don't send during dev
          };

          # Custom package using Logfire
          packages.my-rust-app = pkgs.rustPlatform.buildRustPackage {
            pname = "my-rust-app";
            version = "0.1.0";

            src = ./.; # Your Rust project source

            cargoLock = {
              lockFile = ./Cargo.lock;
            };

            nativeBuildInputs = with pkgs; [
              pkg-config
            ];

            buildInputs = with pkgs; [
              openssl
            ];

            meta = with pkgs.lib; {
              description = "Example Rust application with Logfire";
              license = licenses.mit;
            };
          };
        };

      flake = {
        # NixOS Configuration Example
        nixosConfigurations.my-server = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            # Import the Logfire NixOS module
            inputs.spec-gen-mcp.nixosModules.logfire

            # Optional: agenix for secrets
            agenix.nixosModules.default

            (
              { config, pkgs, ... }:
              {
                # Basic system configuration
                system.stateVersion = "24.05";
                networking.hostName = "my-server";

                # Configure Logfire for this system
                services.logfire = {
                  enable = true;

                  # Use agenix for secure token management
                  tokenFile = config.age.secrets.logfire-token.path;

                  # Or use a direct file (less secure)
                  # tokenFile = "/run/secrets/logfire-token";

                  serviceName = "my-server-prod";
                  serviceVersion = "1.0.0";
                  environment = "production";

                  extraConfig = {
                    OTEL_EXPORTER_OTLP_TIMEOUT = "10000";
                    OTEL_EXPORTER_OTLP_COMPRESSION = "gzip";
                  };
                };

                # Optional: agenix secrets configuration
                age.secrets.logfire-token = {
                  file = ./secrets/logfire-token.age;
                  mode = "0400";
                  owner = "root";
                };

                # Your other system configuration...
                users.users.myuser = {
                  isNormalUser = true;
                  extraGroups = [ "wheel" ];
                };
              }
            )
          ];
        };

        # Darwin (macOS) Configuration Example
        darwinConfigurations.my-macbook = nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs; };
          modules = [
            # Import the Logfire Darwin module
            inputs.spec-gen-mcp.darwinModules.logfire

            (
              { config, pkgs, ... }:
              {
                # Basic system configuration
                system.stateVersion = 5;
                networking.hostName = "my-macbook";

                # Configure Logfire for macOS
                services.logfire = {
                  enable = true;
                  tokenFile = "/Users/you/.config/logfire/token";
                  serviceName = "my-macbook-dev";
                  environment = "development";
                };

                # Your other system configuration...
                users.users.you = {
                  name = "you";
                  home = "/Users/you";
                };
              }
            )
          ];
        };

        # Home Manager Configuration Example (Standalone)
        homeConfigurations."you@my-host" = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = { inherit inputs; };
          modules = [
            # Import the Logfire Home Manager module
            inputs.spec-gen-mcp.homeManagerModules.logfire

            (
              { config, pkgs, ... }:
              {
                home.username = "you";
                home.homeDirectory = "/home/you";
                home.stateVersion = "24.05";

                # Configure Logfire for user environment
                programs.logfire = {
                  enable = true;
                  tokenFile = "${config.xdg.configHome}/logfire/token";
                  serviceName = "you-development";
                  environment = "development";
                  shellIntegration = true;

                  extraConfig = {
                    # Development-specific settings
                    OTEL_EXPORTER_OTLP_TIMEOUT = "5000";
                  };
                };

                # Your other home configuration...
                programs.git.enable = true;
                programs.zsh.enable = true;
              }
            )
          ];
        };

        # NixOS Configuration with Home Manager (Integrated)
        nixosConfigurations.my-workstation = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            # Import both NixOS and Home Manager Logfire modules
            inputs.spec-gen-mcp.nixosModules.logfire
            home-manager.nixosModules.home-manager

            (
              { config, pkgs, ... }:
              {
                system.stateVersion = "24.05";
                networking.hostName = "my-workstation";

                # System-level Logfire (for system services)
                services.logfire = {
                  enable = true;
                  tokenFile = "/run/secrets/logfire-system-token";
                  serviceName = "my-workstation-system";
                  environment = "production";
                };

                # Home Manager configuration
                home-manager = {
                  useGlobalPkgs = true;
                  useUserPackages = true;

                  extraSpecialArgs = { inherit inputs; };

                  users.myuser =
                    { config, ... }:
                    {
                      imports = [
                        inputs.spec-gen-mcp.homeManagerModules.logfire
                      ];

                      # User-level Logfire (for user applications)
                      programs.logfire = {
                        enable = true;
                        tokenFile = "${config.xdg.configHome}/logfire/user-token";
                        serviceName = "myuser-applications";
                        environment = "development";
                      };

                      home.stateVersion = "24.05";
                    };
                };
              }
            )
          ];
        };
      };
    };
}
