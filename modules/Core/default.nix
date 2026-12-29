{
  config,
  inputs,
  self,
  pkgs,
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.disko.nixosModules.disko
    inputs.nur.modules.nixos.default
    inputs.nix-index-database.nixosModules.nix-index
    inputs.flyline.nixosModules.flyline
    "${self}/modules/Hardware"
    ./avahi.nix
    ./boot.nix
    ./catppuccin.nix
    ./failsafe.nix
    ./fonts.nix
    ./i18n.nix
    ./nix-ld.nix
    ./nix.nix
    ./podman.nix
    ./programs.nix
    ./sops.nix
    ./ssh.nix
    ./tailscale.nix
    ./users.nix
    ./zram.nix
  ];

  system = {
    autoUpgrade = {
      enable = lib.mkDefault true;
      flake = lib.mkDefault "github:MCSeekeri/Naomi";
      operation = lib.mkDefault (if lib.isServer config then "switch" else "boot");
      upgrade = lib.mkDefault false;
      allowReboot = lib.mkDefault (lib.isServer config);
      dates = lib.mkDefault (if lib.isServer config then "01:15" else "04:40");
      randomizedDelaySec = lib.mkDefault (if lib.isServer config then "30min" else "0");
      rebootWindow = {
        # 凌晨更新，提神醒脑
        lower = "01:00";
        upper = "04:00";
      };
      runGarbageCollection = true;
    };
    nixos = {
      # 设置此项以自研操作系统
      # 至少，系统信息里面看着是自研的
      # codeName = "";
      # release = "";
    };
    etc.overlay.enable = true;
    nixos-init.enable = true;
    tools.nixos-rebuild.enableRun0Elevation = true;
  };

  nixpkgs = {
    overlays = [
      self.overlays.default
      inputs.nix-vscode-extensions.overlays.default
      (
        _final: prev:
        let
          pythonPackages = prev.python3Packages.overrideScope (
            _pfinal: pprev: {
              fastmcp = pprev.fastmcp.overridePythonAttrs (old: {
                disabledTests = (old.disabledTests or [ ]) ++ [ "test_storage_data_structure" ];
              });
              markitdown = pprev.markitdown.overridePythonAttrs (_old: {
                doCheck = false;
                nativeCheckInputs = [ ];
              });
              sqlalchemy = pprev.sqlalchemy.overridePythonAttrs (_old: {
                version = "2.0.54";
                src = prev.fetchFromGitHub {
                  owner = "sqlalchemy";
                  repo = "sqlalchemy";
                  tag = "rel_2_0_54";
                  hash = "sha256-sAVr3h7c+S30p4SVTmz/cWCKqMlDG+H33vPHIMMlEns=";
                };
                doCheck = false;
              });
            }
          );
        in
        {
          mcp-nixos = prev.mcp-nixos.override { python3Packages = pythonPackages; };
          hindsight-api-slim =
            (prev.hindsight-api-slim.override { python3Packages = pythonPackages; }).overridePythonAttrs
              (old: {
                postPatch = (old.postPatch or "") + ''
                  substituteInPlace hindsight_api/engine/providers/openai_compatible_llm.py \
                    --replace-fail 'from openai import APIConnectionError, APIStatusError, AsyncOpenAI, LengthFinishReasonError' 'from openai import APIConnectionError, APIStatusError, AsyncOpenAI, LengthFinishReasonError, Timeout'
                  substituteInPlace hindsight_api/engine/providers/openai_compatible_llm.py \
                    --replace-fail 'build_sdk_timeout(self.timeout)' 'build_sdk_timeout(self.timeout, Timeout)'
                  substituteInPlace hindsight_api/engine/providers/openai_responses_llm.py \
                    --replace-fail 'from openai import APIConnectionError, APIStatusError, AsyncOpenAI' 'from openai import APIConnectionError, APIStatusError, AsyncOpenAI, Timeout'
                  substituteInPlace hindsight_api/engine/providers/openai_responses_llm.py \
                    --replace-fail 'build_sdk_timeout(self.timeout)' 'build_sdk_timeout(self.timeout, Timeout)'
                '';
              });
        }
      )
    ];
  };

  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    extraSpecialArgs = {
      inherit self inputs;
      lib = (import "${self}/lib") {
        lib = import "${inputs.home-manager}/modules/lib/stdlib-extended.nix" inputs.nixpkgs.lib;
      };
    };
    sharedModules = [
      inputs.nix-index-database.homeModules.nix-index
      # comma：`, 包名` 临时运行任意包，配合上面的 nix-index 数据库
      { programs.nix-index-database.comma.enable = true; }
      "${self}/modules/Home/xdg.nix"
    ];
  };

  networking = {
    networkmanager = {
      enable = lib.mkDefault false;
      dns = "systemd-resolved";
    };
    useNetworkd = true; # 实验性启用
    nftables.enable = true;
  };

  boot.kernel.sysctl = {
    "net.core.default_qdisc" = lib.mkDefault "fq";
    "net.ipv4.tcp_congestion_control" = lib.mkDefault "bbr";
    "net.ipv4.tcp_fastopen" = lib.mkDefault 3;
    "net.ipv4.tcp_mtu_probing" = lib.mkDefault 1;
    "net.ipv4.tcp_slow_start_after_idle" = lib.mkDefault 0;

    "vm.min_free_kbytes" = lib.mkDefault 65536;
  };

  services = {
    phpfpm.phpOptions = {
      "session.upload_progress.enabled" = 0;
    };
    userborn.enable = true;
    resolved = {
      enable = true;
      settings.Resolve = {
        MulticastDNS = lib.mkDefault false;
        LLMNR = lib.mkDefault false;
        DNS = lib.mkDefault [
          "1.1.1.1#cloudflare-dns.com"
          "1.0.0.1#cloudflare-dns.com"
          "8.8.8.8#dns.google"
          "8.8.4.4#dns.google"
        ];
        FallbackDNS = lib.mkDefault [
          "1.1.1.1#cloudflare-dns.com"
          "8.8.8.8#dns.google"
        ];
        DNSOverTLS = lib.mkDefault "opportunistic";
      };
    };
    journald.settings.Journal = {
      SystemMaxUse = lib.mkDefault "1G";
      MaxRetentionSec = lib.mkDefault "1month";
    };

    harmonia.gc = {
      enable = lib.mkDefault true;
      automatic = lib.mkDefault true;
      dates = lib.mkDefault "daily";
      deleteOlderThan = lib.mkDefault "7d";
      persistent = lib.mkDefault true;
    };

    ananicy = lib.mkIf (lib.isAttended config) {
      enable = lib.mkDefault true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
      settings.cgroup_realtime_workaround = false;
    };

    scx-loader = lib.mkIf (lib.isAttended config) {
      enable = lib.mkDefault true;
      config.default_sched = "scx_bpfland";
    };
  };

  environment = {
    stub-ld.enable = lib.mkForce false;
  };

  security = {
    polkit.enable = true;
    sudo.enable = false;
    run0 = {
      enable = true;
      sudo-shim.enable = true;
      persistentAuth = {
        enable = true;
        enableRemote = true;
      };
    };
    tpm2.enable = lib.mkDefault true;
    apparmor.enable = true;
    # AppArmor 在 NixOS 下作用不大，主要应该在 Systemd 上发力
  };

  systemd = {
    coredump.settings.Coredump = {
      Storage = "none";
    }; # 不需要转储
    # enableStrictShellChecks = true;
    # [TODO] 等我整明白如何给上游提交 PR 修复这些问题再说
    network.wait-online.enable = lib.mkDefault (lib.isServer config);
    oomd = {
      enable = true;
      enableRootSlice = true;
      enableUserSlices = true;
      enableSystemSlice = true;
    };
  };

  virtualisation.vmVariant = {
    imports = [ "${modulesPath}/profiles/qemu-guest.nix" ];
    virtualisation = {
      cores = lib.mkDefault 4;
      memorySize = lib.mkDefault 4096;
      diskSize = lib.mkDefault 16384;
      graphics = lib.mkDefault true;
    };

    virtualisation.forwardPorts = lib.forEach config.services.openssh.ports (port: {
      from = "host";
      host.port = port;
      guest.port = port;
    });

    system.nixos-init.enable = lib.mkForce false;
    hardware = {
      cpu.type = lib.mkForce "qemu";
      gpu = {
        igpu = lib.mkForce "none";
        dgpu = lib.mkForce "none";
      };
    };
    services = {
      btrfs.autoScrub.enable = lib.mkForce false;
      beesd.filesystems = lib.mkForce { };
      snapper.configs = lib.mkForce { };
    };

    sops.validateSopsFiles = lib.mkForce false;
  };

  systemd.services = {
    mandb.serviceConfig = lib.serviceHardening { };
    nscd.serviceConfig = lib.serviceHardening {
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
      ];
      ProtectHome = "read-only";
    };
  };
}
