{ inputs, lib, ... }:
let
  entries = dir: lib.mapAttrsToList (name: type: { inherit name type; }) (builtins.readDir dir);
  scan =
    prefix: dir:
    lib.concatMap (
      entry:
      let
        path = dir + "/${entry.name}";
        name = if prefix == "" then entry.name else "${prefix}/${entry.name}";
        hidden = lib.hasPrefix "." entry.name || lib.hasPrefix "_" entry.name;
        isModuleFile =
          entry.type == "regular"
          && lib.hasSuffix ".nix" entry.name
          && entry.name != "default.nix"
          && entry.name != "flake-module.nix";
      in
      if hidden then
        [ ]
      else if entry.type == "directory" then
        if builtins.pathExists (path + "/default.nix") then
          [ (lib.nameValuePair (lib.removeSuffix ".nix" name) path) ]
        else
          scan name path
      else if isModuleFile then
        [ (lib.nameValuePair (lib.removeSuffix ".nix" name) path) ]
      else
        [ ]
    ) (entries dir);

  modules = lib.listToAttrs (scan "" ./.);
  mkModule =
    path: args:
    let
      inner = import path;
      injected = {
        inherit inputs;
        inherit (inputs) self;
        lib = inputs.self.lib;
      };
      missingArgs = builtins.filter (name: !(args ? ${name} || injected ? ${name})) (
        builtins.attrNames (builtins.functionArgs inner)
      );
    in
    if builtins.isFunction inner then
      inner (args // injected // lib.genAttrs missingArgs (name: args.config._module.args.${name}))
    else
      inner;
in
{
  flake = {
    nixosModules = lib.mapAttrs (_: mkModule) (
      lib.filterAttrs (name: _: !lib.hasPrefix "Home/" name) modules
    );
    homeModules = lib.mapAttrs (_: mkModule) (
      lib.filterAttrs (name: _: lib.hasPrefix "Home/" name) modules
    );
  };
}
