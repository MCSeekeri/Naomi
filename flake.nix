{
  description = "Naomi Flake Configuration";

  nixConfig = {
    extra-substituters = [ "https://nix.mcseekeri.com?priority=51" ];
    extra-trusted-public-keys = [ "nix.mcseekeri.com-1:3gd0/2u7IOF7YooxEiBbWTvRCYGC53S2UoqFdnCUYHc=" ];
    extra-experimental-features = [ "pipe-operators" ];
  };

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst"; # 官方源
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    systems.url = "github:nix-systems/default";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        home-manager.follows = "home-manager";
      };
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        nur.follows = "nur";
        systems.follows = "systems";
      };
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak";

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    chinese-fonts-overlay = {
      url = "github:brsvh/chinese-fonts-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niks3 = {
      url = "github:Mic92/niks3";
      inputs = {
        nixpkgs.follows = "nixpkgs";
      };
    };

    flyline = {
      url = "github:HalFrgrd/flyline";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
      };
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { lib, inputs, ... }: {
        imports = [
          inputs.flake-parts.flakeModules.easyOverlay
          inputs.treefmt-nix.flakeModule
          ./hosts/flake-module.nix
          ./modules/flake-module.nix
          ./pkgs/flake-module.nix
        ];
        systems = [ "x86_64-linux" ];

        flake.lib = import ./lib { inherit lib; };

        perSystem =
          {
            pkgs,
            system,
            config,
            lib,
            ...
          }:
          let
            devPackages = with pkgs; [
              sops
              age
              home-manager
              nh
              nixfmt
              libressl # openssl rand -hex 64
              nix-melt
              nix-tree
              nix-fast-build
              nix-eval-jobs
              nixos-rebuild-ng
              config.treefmt.build.wrapper
            ];
          in
          {
            treefmt.config = import ./treefmt.nix;

            _module.args.pkgs = import inputs.nixpkgs {
              inherit system;
              config = {
                allowUnfree = true;
                allowAliases = false;
              };
              overlays = [ ];
            };

            checks =
              lib.mapAttrs' (name: host: lib.nameValuePair "nixos-${name}" host.config.system.build.toplevel)
                (
                  lib.filterAttrs (
                    _: host: host.pkgs.stdenv.hostPlatform.system == system
                  ) inputs.self.nixosConfigurations
                );

            devShells.default = pkgs.mkShell {
              packages = devPackages;
              shellHook = ''
                export fish_complete_path="${lib.makeSearchPath "share/fish/vendor_completions.d" devPackages}:$fish_complete_path"
              '';
            };

            apps.check = {
              program = pkgs.writeShellApplication {
                name = "check";
                runtimeInputs = [
                  pkgs.nix-fast-build
                  pkgs.nix-eval-jobs
                ];
                text = ''
                  nix-fast-build --skip-cached "$@"
                '';
              };
            };
          };
      }
    );
}
