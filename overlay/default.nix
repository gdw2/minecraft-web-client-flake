final: prev:
let
  callPackage = prev.lib.callPackageWith (final // prev);
in
{
  minecraft-web-client = callPackage ./.. { };
}
