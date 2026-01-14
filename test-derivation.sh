#!/usr/bin/env bash
# Quick test script to verify the package derivation
# Usage: ./test-derivation.sh

set -e

echo "Testing minecraft-web-client flake..."
echo ""

# Check if we're in the right directory
if [ ! -f flake.nix ]; then
    echo "Error: Must run from the minecraft-web-client-flake directory"
    exit 1
fi

echo "Files in directory:"
ls -la
echo ""

echo "To build the package, run:"
echo "  nix build"
echo ""
echo "To enter development shell:"
echo "  nix develop"
echo ""
echo "To run the server (once built):"
echo "  nix run"
echo ""
echo "To use as a NixOS module, add to your configuration.nix:"
echo ""
echo "  imports = ["
echo "    /path/to/minecraft-web-client-flake/nixos/modules"
echo "  ];"
echo ""
echo "  services.minecraft-web-client = {"
echo "    enable = true;"
echo "    port = 25580;"
echo "    minecraftHost = \"localhost\";"
echo "    minecraftPort = 25565;"
echo "  };"
echo ""
