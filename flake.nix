{
  description = "Minecraft Web Client - A Minecraft client running in your browser";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          minecraft-web-client = import ./default.nix { inherit pkgs; };
        }
      );

      overlays.default = import ./overlay/default.nix;

      nixosModules = {
        default = import ./nixos/modules/default.nix;
      };

      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.mkShell {
            packages = with pkgs; [
              nodejs
            ];
          };
        }
      );
    };
}
