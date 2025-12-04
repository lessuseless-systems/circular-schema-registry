# Contributing to spec-gen-mcp

Thank you for your interest in contributing to spec-gen-mcp! This project provides Dendritic Nix modules for various development tools and integrations.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Creating New Aspects](#creating-new-aspects)
- [Testing Your Changes](#testing-your-changes)
- [Submitting Changes](#submitting-changes)
- [Style Guidelines](#style-guidelines)
- [Documentation](#documentation)

## Code of Conduct

This project follows the principles of respect, inclusivity, and constructive collaboration. Please be considerate in all interactions.

## How Can I Contribute?

### Reporting Bugs

Before creating a bug report:
1. Check existing issues to avoid duplicates
2. Test with the latest version
3. Gather relevant information (OS, Nix version, configuration)

When filing a bug report, include:
- Clear, descriptive title
- Steps to reproduce
- Expected vs actual behavior
- Configuration snippets (sanitized of secrets)
- Error messages and logs
- System information

### Suggesting Enhancements

Enhancement suggestions are welcome! Please include:
- Clear description of the enhancement
- Use cases and motivation
- Examples of how it would work
- Any potential drawbacks or considerations

### Creating New Aspects

We welcome new aspects! Good candidates include:
- Development tools with Rust/Nix integration
- Observability and monitoring tools
- CI/CD integrations
- Development environment configurations

## Development Setup

### Prerequisites

- Nix with flakes enabled
- Git
- Basic understanding of:
  - Nix language and module system
  - flake-parts
  - The Dendritic pattern

### Setup

```bash
# Clone the repository
git clone https://github.com/lessuseless-systems/spec-gen-mcp.git
cd spec-gen-mcp

# Enter development shell
nix develop

# Or use direnv
echo "use flake" > .envrc
direnv allow
```

### Project Structure

```
spec-gen-mcp/
├── flake.nix              # Flake entrypoint (auto-generated)
├── modules/               # Dendritic aspects (auto-imported)
│   ├── dendritic.nix     # Dendritic support
│   ├── aspect-name.nix   # Each aspect is a flake-parts module
│   └── aspect-name.md    # Documentation for each aspect
├── examples/             # Usage examples
│   ├── flake-example.nix
│   └── README.md
├── README.md             # Project overview
├── CHANGELOG.md          # Version history
└── CONTRIBUTING.md       # This file
```

## Creating New Aspects

### Aspect Template

Create a new file `modules/my-aspect.nix`:

```nix
# Brief description of what this aspect does
#
# Usage:
#   flake.myAspect.enable = true;
#
# Example:
#   services.myAspect.enable = true;  # On NixOS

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

  # Shared configuration at flake level
  cfg = config.flake.myAspect or {
    enable = false;
  };

in
{
  # Flake-level options (shared across all platforms)
  options.flake.myAspect = {
    enable = mkEnableOption "My Aspect";
    
    # Add shared configuration options
    option1 = mkOption {
      type = types.str;
      default = "default-value";
      description = "Description of option1";
    };
  };

  config = mkIf cfg.enable {
    # NixOS configuration
    flake.modules.nixos.myAspect = {
      config,
      pkgs,
      lib,
      ...
    }: {
      options.services.myAspect = {
        enable = mkEnableOption "My Aspect on NixOS";
        # Platform-specific options
      };

      config = mkIf config.services.myAspect.enable {
        # NixOS-specific configuration
        environment.systemPackages = [ ];
        # ...
      };
    };

    # Darwin (macOS) configuration
    flake.modules.darwin.myAspect = {
      config,
      pkgs,
      lib,
      ...
    }: {
      options.services.myAspect = {
        enable = mkEnableOption "My Aspect on macOS";
        # Platform-specific options
      };

      config = mkIf config.services.myAspect.enable {
        # macOS-specific configuration
        environment.systemPackages = [ ];
        # ...
      };
    };

    # Home Manager configuration
    flake.modules.homeManager.myAspect = {
      config,
      pkgs,
      lib,
      ...
    }: {
      options.programs.myAspect = {
        enable = mkEnableOption "My Aspect for user environment";
        # User-specific options
      };

      config = mkIf config.programs.myAspect.enable {
        # User-level configuration
        home.packages = [ ];
        # ...
      };
    };

    # Per-system outputs (packages, devShells, etc.)
    perSystem = {
      config,
      pkgs,
      system,
      ...
    }: mkIf cfg.enable {
      devShells.myAspect = pkgs.mkShell {
        name = "my-aspect-dev";
        buildInputs = [ ];
        shellHook = ''
          echo "My Aspect Development Environment"
        '';
      };
    };
  };
}
```

### Key Principles

1. **Aspect-Oriented**: Configure the same feature across multiple platforms
2. **No specialArgs**: Use let-bindings or flake-level options for sharing values
3. **Feature Closure**: Everything for the feature in one file
4. **Self-Documenting**: Include comments and clear option descriptions
5. **Platform-Aware**: Handle platform differences appropriately

### Sharing Values Between Platforms

Use let-bindings or flake-level options, NOT specialArgs:

```nix
let
  # Shared value via let-binding
  serviceName = "my-service";
  
  # Or via flake-level option
  cfg = config.flake.myAspect;
in
{
  flake.modules.nixos.myAspect = {
    # Use serviceName or cfg.* here
  };
  
  flake.modules.darwin.myAspect = {
    # Use the same values here
  };
}
```

## Testing Your Changes

### Local Testing

Create a test flake to verify your aspect:

```nix
# test/flake.nix
{
  inputs.spec-gen-mcp.url = "path:/path/to/spec-gen-mcp";
  
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } {
    imports = [ inputs.spec-gen-mcp.flakeModules.myAspect ];
    
    flake.myAspect.enable = true;
    
    # Test NixOS configuration
    nixosConfigurations.test = /* ... */;
  };
}
```

### Testing Commands

```bash
# Check flake syntax
nix flake check

# Build a test configuration
nix build .#nixosConfigurations.test.config.system.build.toplevel

# Enter development shell
nix develop .#myAspect

# Test on different platforms
nix build .#nixosConfigurations.test --system x86_64-linux
nix build .#darwinConfigurations.test --system aarch64-darwin
```

### Testing Checklist

- [ ] Flake builds without errors
- [ ] Options are properly documented
- [ ] Works on NixOS (if applicable)
- [ ] Works on Darwin/macOS (if applicable)
- [ ] Works with Home Manager (if applicable)
- [ ] Development shell is functional
- [ ] Examples work as documented
- [ ] No hardcoded paths or system-specific values
- [ ] Secrets are handled securely (tokenFile, not token)

## Submitting Changes

### Commit Messages

Follow conventional commits format:

```
type(scope): brief description

Longer description if needed.

Fixes #123
```

Types:
- `feat`: New feature or aspect
- `fix`: Bug fix
- `docs`: Documentation changes
- `refactor`: Code refactoring
- `test`: Adding tests
- `chore`: Maintenance tasks

Examples:
```
feat(logfire): add support for custom endpoints

Add configuration option for custom Logfire API endpoints,
useful for self-hosted instances.

Fixes #42
```

```
docs(logfire): improve troubleshooting section

Add more common issues and solutions to the troubleshooting
section based on user feedback.
```

### Pull Request Process

1. **Fork and Branch**
   ```bash
   git checkout -b feat/my-new-aspect
   ```

2. **Make Changes**
   - Follow the aspect template
   - Add documentation
   - Create examples
   - Test thoroughly

3. **Update Documentation**
   - Add aspect documentation (`modules/my-aspect.md`)
   - Update main README if needed
   - Update CHANGELOG.md
   - Add examples

4. **Commit and Push**
   ```bash
   git add .
   git commit -m "feat(my-aspect): add new aspect for X"
   git push origin feat/my-new-aspect
   ```

5. **Create Pull Request**
   - Clear title and description
   - Reference related issues
   - Explain motivation and approach
   - Include testing information
   - Check all items in PR template

6. **Review Process**
   - Maintainers will review
   - Address feedback
   - Update as needed
   - Once approved, will be merged

## Style Guidelines

### Nix Code Style

- Use 2 spaces for indentation
- Use `inherit` when possible
- Prefer `mkIf` over nested conditionals
- Use descriptive variable names
- Add comments for complex logic
- Group related options together

Example:
```nix
{
  options.services.myAspect = {
    enable = mkEnableOption "My Aspect";
    
    # Group related options
    token = mkOption { /* ... */ };
    tokenFile = mkOption { /* ... */ };
    
    # Another group
    serviceName = mkOption { /* ... */ };
    serviceVersion = mkOption { /* ... */ };
  };
  
  config = mkIf cfg.enable {
    # Implementation
  };
}
```

### Documentation Style

- Use clear, concise language
- Include examples for each option
- Provide use cases
- Add troubleshooting tips
- Link to external resources
- Use markdown formatting consistently

### File Naming

- Aspects: `modules/aspect-name.nix`
- Documentation: `modules/aspect-name.md`
- Examples: `examples/aspect-name-example.nix`
- Use kebab-case for file names

## Documentation

### Required Documentation

Each aspect must include:

1. **Module Documentation** (`modules/aspect-name.md`)
   - Overview and features
   - Quick start guide
   - Configuration options table
   - Usage examples
   - Advanced scenarios
   - Troubleshooting
   - Related resources

2. **Inline Comments**
   - Module purpose at top of file
   - Complex logic explanations
   - Option descriptions
   - Usage examples in comments

3. **Examples** (`examples/`)
   - Basic usage example
   - Common scenarios
   - Integration patterns

4. **README Updates**
   - Add to available aspects list
   - Update table of contents if needed

### Documentation Template

See `modules/logfire.md` as a reference template.

## Questions?

- Open an issue for questions
- Check existing issues and discussions
- Review Dendritic pattern documentation
- Consult flake-parts documentation

## Resources

- [Dendritic Pattern](https://github.com/mightyiam/dendritic)
- [flake-parts](https://flake.parts)
- [Nix Pills](https://nixos.org/guides/nix-pills/)
- [NixOS Manual](https://nixos.org/manual/nixos/stable/)
- [Home Manager Manual](https://nix-community.github.io/home-manager/)

## License

By contributing, you agree that your contributions will be licensed under the Apache License 2.0.

---

Thank you for contributing to spec-gen-mcp! Your efforts help make Nix development tools more accessible and easier to use.