# Example: Complete system flake with minecraft-web-client
#
# Save this as ~/.config/nixpkgs/flake.nix or /etc/nixos/flake.nix

{
  description = "My NixOS system configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    minecraft-web-client = {
      url = "path:/home/gdw/code/minecraft-web-client-flake";  # Or github:yourusername/minecraft-web-client-flake
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
      # For nixos-rebuild
      nixosConfigurations.default = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          ./configuration.nix
          minecraft-web-client.nixosModules.default
        ];
      };

      # For home-manager (if you use it)
      homeConfigurations.default = import ./home.nix {
        inherit pkgs;
        lib = nixpkgs.lib;
      };
    };
}
