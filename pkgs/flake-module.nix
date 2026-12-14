{ lib, ... }: {
  perSystem =
    { pkgs, ... }:
    let
      packageNames = builtins.attrNames (
        lib.filterAttrs (
          name: type:
          type == "directory" && !lib.hasPrefix "." name && builtins.pathExists (./. + "/${name}/default.nix")
        ) (builtins.readDir ./.)
      );
      packages = lib.genAttrs packageNames (name: pkgs.callPackage (./. + "/${name}") { });
    in
    {
      inherit packages;
      overlayAttrs = packages;
    };
}
