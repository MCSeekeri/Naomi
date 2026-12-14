{ inputs, lib, ... }:
let
  hostsDir = ./.;
  isHost =
    name: type:
    type == "directory"
    && !lib.hasPrefix "." name
    && builtins.pathExists (hostsDir + "/${name}/default.nix");
  hostNames = builtins.attrNames (lib.filterAttrs isHost (builtins.readDir hostsDir));
  mkHost =
    name:
    inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = {
        inherit inputs;
        inherit (inputs) self;
        lib = inputs.self.lib;
      };
      modules = [ (hostsDir + "/${name}") ];
    };
in
{
  flake.nixosConfigurations = lib.genAttrs hostNames mkHost;
}
