# Minecraft Web Client Flake

A Nix flake for [minecraft-web-client](https://github.com/zardoy/minecraft-web-client) - A Minecraft client running in your browser.

## Features

- Self-hosted Minecraft web client
- Pre-configured to connect to local Minecraft server (localhost:25565)
- Runs on port 25580 by default
- NixOS module with systemd service
- Security hardened

## Usage

### As a Flake Dependency

Add to your flake inputs:
```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    minecraft-web-client.url = "github:yourusername/minecraft-web-client-flake";
  };

  outputs = { self, nixpkgs, minecraft-web-client, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ minecraft-web-client.overlays.default ];
      };
    in
    {
      # Use the package
      packages.${system}.my-client = pkgs.minecraft-web-client;
    };
}
```

### Using the Package Directly

```bash
# Run the server
nix run github:yourusername/minecraft-web-client-flake#minecraft-web-client
```

### As a NixOS Module

Import the module in your `configuration.nix`:
```nix
{ config, pkgs, ... }:

{
  imports = [
    # Path to the module
    /path/to/minecraft-web-client-flake/nixos/modules
  ];

  services.minecraft-web-client = {
    enable = true;
    port = 25580;
    minecraftHost = "localhost";
    minecraftPort = 25565;
  };
}
```

Or with flakes:
```nix
{ inputs, ... }:

{
  imports = [
    inputs.minecraft-web-client.nixosModules.default
  ];

  services.minecraft-web-client = {
    enable = true;
    port = 25580;
  };
}
```

## Options

| Option | Default | Description |
|--------|---------|-------------|
| `services.minecraft-web-client.enable` | `false` | Enable the service |
| `services.minecraft-web-client.port` | `25580` | Web server port |
| `services.minecraft-web-client.minecraftHost` | `"localhost"` | Minecraft server host |
| `services.minecraft-web-client.minecraftPort` | `25565` | Minecraft server port |
| `services.minecraft-web-client.user` | `"minecraft-web"` | Service user |
| `services.minecraft-web-client.group` | `"minecraft-web"` | Service group |
| `services.minecraft-web-client.dataDir` | `/var/lib/minecraft-web-client` | Data directory |

## Development

Enter development shell:
```bash
nix develop
```

## Updating

To update to a new version:

1. Update `version` in `default.nix`
2. Get the new hash:
   ```bash
   nix-prefetch-url https://github.com/zardoy/minecraft-web-client/releases/download/vNEW_VERSION/self-host.zip
   ```
3. Update the `sha256` in `default.nix`

## License

MIT - See [minecraft-web-client](https://github.com/zardoy/minecraft-web-client) for original license.
