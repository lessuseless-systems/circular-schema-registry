# spec-gen-mcp

**Dendritic Nix modules for MCP (Model Context Protocol) specification generation and related tooling**

## Overview

This repository contains [Dendritic](https://github.com/mightyiam/dendritic) Nix configuration modules (aspects) that can be shared and reused across different Nix configurations. Each module follows the aspect-oriented pattern where a single file configures the same feature across multiple system types (NixOS, Darwin, Home Manager).

## Structure

```
spec-gen-mcp/
├── flake.nix           # Flake entrypoint using flake-parts and import-tree
├── modules/            # Dendritic aspects (auto-imported)
│   ├── dendritic.nix   # Dendritic pattern support
│   └── logfire.nix     # Pydantic Logfire Rust SDK observability
└── README.md           # This file
```

## Available Aspects

### 🔥 Logfire - Observability for Rust Applications

The Logfire aspect provides cross-platform integration of the [Pydantic Logfire Rust SDK](https://github.com/pydantic/logfire-rust), enabling easy observability for Rust applications across NixOS, macOS, and user environments.

**Features:**
- Zero-configuration OpenTelemetry setup
- Cross-platform support (Linux, macOS)
- Development shells with Rust tooling
- Secure token management
- Environment-aware configurations

**Quick Start:**

```nix
# In your flake.nix inputs
{
  inputs.spec-gen-mcp.url = "github:lessuseless-systems/spec-gen-mcp";
}

# Enable Logfire aspect
{
  flake.logfire = {
    enable = true;
    logLevel = "info";
  };

  # NixOS configuration
  services.logfire = {
    enable = true;
    tokenFile = "/run/secrets/logfire-token";
    serviceName = "my-server";
    environment = "production";
  };

  # Home Manager configuration
  programs.logfire = {
    enable = true;
    tokenFile = "${config.xdg.configHome}/logfire/token";
    environment = "development";
  };
}
```

See [modules/logfire.md](modules/logfire.md) for complete documentation.

## Usage

### As a Flake Input

Add this repository as a flake input:

```nix
{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    spec-gen-mcp.url = "github:lessuseless-systems/spec-gen-mcp";
  };

  outputs = inputs@{ self, flake-parts, ... }: 
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        # Import specific aspects
        inputs.spec-gen-mcp.flakeModules.logfire
      ];
      
      # Configure the aspect
      flake.logfire.enable = true;
    };
}
```

### Importing Individual Aspects

Each aspect can be imported independently:

```nix
{
  imports = [
    inputs.spec-gen-mcp.flakeModules.logfire
  ];
}
```

### Using in NixOS Configurations

```nix
# configuration.nix or in your flake
{
  imports = [
    inputs.spec-gen-mcp.nixosModules.logfire
  ];

  services.logfire = {
    enable = true;
    tokenFile = config.age.secrets.logfire-token.path;
  };
}
```

### Using in nix-darwin Configurations

```nix
# darwin-configuration.nix or in your flake
{
  imports = [
    inputs.spec-gen-mcp.darwinModules.logfire
  ];

  services.logfire = {
    enable = true;
    tokenFile = "/Users/you/.secrets/logfire-token";
  };
}
```

### Using in Home Manager

```nix
# home.nix or in your flake
{
  imports = [
    inputs.spec-gen-mcp.homeManagerModules.logfire
  ];

  programs.logfire = {
    enable = true;
    tokenFile = "${config.xdg.configHome}/logfire/token";
  };
}
```

## Development

### Local Development

```bash
# Clone the repository
git clone https://github.com/lessuseless-systems/spec-gen-mcp.git
cd spec-gen-mcp

# Enter development shell
nix develop

# Or enter the Logfire-specific dev shell
nix develop .#logfire
```

### Adding New Aspects

To add a new aspect:

1. Create a new file in `modules/` (e.g., `modules/my-aspect.nix`)
2. Write it as a flake-parts module following the Dendritic pattern:

```nix
{
  inputs,
  config,
  lib,
  ...
}:
let
  cfg = config.flake.myAspect or { enable = false; };
in
{
  # Flake-level options
  options.flake.myAspect = {
    enable = lib.mkEnableOption "My Aspect";
    # ... other shared options
  };

  config = lib.mkIf cfg.enable {
    # NixOS configuration
    flake.modules.nixos.myAspect = { ... };

    # Darwin configuration
    flake.modules.darwin.myAspect = { ... };

    # Home Manager configuration
    flake.modules.homeManager.myAspect = { ... };

    # Per-system configuration
    perSystem = { pkgs, ... }: { ... };
  };
}
```

3. The file will be automatically imported by `import-tree`
4. Document your aspect in `modules/my-aspect.md`

### Testing

Test your aspects locally by creating a test flake:

```nix
{
  inputs.spec-gen-mcp.url = "path:/path/to/spec-gen-mcp";
  
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } {
    imports = [ inputs.spec-gen-mcp.flakeModules.logfire ];
    
    flake.logfire.enable = true;
  };
}
```

## Why Dendritic?

The Dendritic pattern provides several advantages:

1. **Aspect-Oriented**: Configure the same feature across multiple platforms in one place
2. **No specialArgs**: Use let-bindings or flake-level options to share values
3. **No Manual Imports**: All modules are auto-imported via `import-tree`
4. **Feature Closures**: Everything for a feature is in one file
5. **Flexible Organization**: No enforced directory structure

Learn more about the [Dendritic pattern](https://github.com/mightyiam/dendritic).

## Architecture

### Flake Structure

```nix
# flake.nix (auto-generated)
{
  outputs = inputs: 
    inputs.flake-parts.lib.mkFlake { inherit inputs; } 
      (inputs.import-tree ./modules);
  
  inputs = {
    flake-file.url = "github:vic/flake-file";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    # ...
  };
}
```

All modules in `./modules` are automatically loaded as flake-parts modules.

### Module Pattern

Each aspect module:
- Is a flake-parts module
- Defines flake-level options for shared configuration
- Contributes to `flake.modules.nixos.*`, `flake.modules.darwin.*`, `flake.modules.homeManager.*`
- Can define `perSystem` outputs (packages, devShells, etc.)
- Contains its own documentation

## Contributing

Contributions are welcome! Please:

1. Follow the Dendritic pattern
2. Keep each aspect self-contained
3. Document your aspects thoroughly
4. Test across platforms when possible
5. Submit a PR with clear description

## Resources

- [Dendritic Pattern](https://github.com/mightyiam/dendritic)
- [Dendrix Community](https://github.com/vic/dendrix)
- [flake-parts Documentation](https://flake.parts)
- [import-tree](https://github.com/vic/import-tree)
- [flake-file](https://github.com/vic/flake-file)

## License

This project is licensed under the Apache 2.0 License - see the LICENSE file for details.

## Acknowledgments

- [Dendritic pattern](https://github.com/mightyiam/dendritic) by [@mightyiam](https://github.com/mightyiam)
- [Dendrix](https://github.com/vic/dendrix) community by [@vic](https://github.com/vic)
- [Pydantic Logfire](https://logfire.pydantic.dev) by the Pydantic team