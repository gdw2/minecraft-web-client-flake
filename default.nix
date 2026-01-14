{ pkgs }:

let
  version = "0.1.99";

  # Hash obtained from: nix hash file /tmp/self-host.zip
  src = pkgs.fetchurl {
    url = "https://github.com/zardoy/minecraft-web-client/releases/download/v${version}/self-host.zip";
    sha256 = "sha256-onSJHc7gVztKqtz1MXsplnJtUq4EVl4kLUiu/ejBhXI=";
  };
in
pkgs.stdenv.mkDerivation {
  pname = "minecraft-web-client";
  inherit version src;

  nativeBuildInputs = [ pkgs.unzip ];

  unpackPhase = ''
    unzip $src
  '';

  installPhase = ''
    mkdir -p $out/share/minecraft-web-client
    cp -r * $out/share/minecraft-web-client/

    mkdir -p $out/bin
    ln -sf ../share/minecraft-web-client/server.js $out/bin/minecraft-web-client
  '';

  dontPatchShebangs = true;

  meta = {
    description = "Minecraft Web Client - A Minecraft client running in your browser";
    homepage = "https://github.com/zardoy/minecraft-web-client";
    license = pkgs.lib.licenses.mit;
    maintainers = [ ];
    platforms = pkgs.lib.platforms.linux;
  };
}
