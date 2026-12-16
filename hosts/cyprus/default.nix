{
  config,
  lib,
  self,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    "${self}/modules/Core"
    "${self}/modules/Core/prc.nix"

    "${self}/modules/Server/clamav.nix"
    "${self}/modules/Server/virt/libvirt.nix"
    # "${self}/modules/Server/virt/virtualbox.nix"

    "${self}/modules/Desktop/umbriel.nix"
    "${self}/modules/Desktop/kmscon.nix"
    "${self}/modules/Desktop/sunshine.nix"
    "${self}/modules/Desktop/gaming.nix"
    "${self}/modules/Desktop/obs.nix"
    "${self}/modules/Desktop/fcitx5.nix"
    "${self}/modules/Desktop/adb.nix"
    "${self}/modules/Desktop/waydroid.nix"
    "${self}/modules/Desktop/cups.nix"
    "${self}/modules/Desktop/embedded.nix"
    "${self}/modules/Desktop/yubikey.nix"
    "${self}/modules/Desktop/extra-fonts.nix"
    "${self}/modules/Desktop/appimage.nix"

    "${self}/modules/Services/archisteamfarm.nix"
    "${self}/modules/Services/dae"
    "${self}/modules/Services/geph.nix"
    "${self}/modules/Services/hindsight.nix"
    "${self}/modules/Services/localsend.nix"

    "${self}/modules/Games/retro.nix"
    "${self}/modules/Games/minecraft.nix"

    "${self}/modules/Services/peerbanhelper.nix"

    "${self}/users/mcseekeri"
  ];

  home-manager = {
    sharedModules = [
      inputs.plasma-manager.homeModules.plasma-manager # 「No 模块，No 覆盖」，Nix 的这句名言想必大家都熟记于心吧……
      {
        home.file."steam/steam/steam_dev.cfg".text = ''
          @nClientDownloadEnableHTTP2PlatformLinux 0
          unShaderBackgroundProcessingThreads 16
        '';
      }
    ];

    users.mcseekeri = {
      xdg.configFile."umbriel/host.toml".text = ''
        [output."BOE 0x0B38 0x00000003"]
        scale = 1.25
        vrr = "fullscreen"

        [input.cursor]
        theme = "Bibata-Modern-Classic"
        size = 32

        [input.touchpad]
        natural_scroll = true

        [include]
        files = [ "/run/current-system/sw/share/umbriel/effects/border/pulse/effect.toml" ]

        [effects]
        border = "pulse"

        [keybinds]
        "Mod+T" = "spawn kitty"
        "Mod+E" = "spawn nautilus"

        "Mod+R" = "spawn noctalia msg panel-toggle launcher"
        "Mod+V" = "spawn noctalia msg panel-toggle clipboard"
        "Mod+S" = "spawn noctalia msg panel-toggle control-center"
        "Mod+D" = { action = "overview-toggle", repeat = false }
        "Mod+Shift+L" = "spawn noctalia msg session lock"
        "Mod+Shift+A" = "spawn noctalia msg screenshot-annotate"
        "Alt+Tab" = "spawn noctalia msg window-switcher hold"
        "Print" = "spawn noctalia msg screenshot-annotate"

        "Mod+Shift+E" = "session-quit"
        "Mod+Escape" = "overview-close"

        "Mod+Shift+V" = "window-toggle-floating"
        "Mod+F" = "window-toggle-maximize"
        "Mod+Shift+F" = "window-toggle-fullscreen"

        "Mod+Ctrl+R" = "window-cycle-primary-extent"
        "Mod+Ctrl+Shift+R" = "window-cycle-primary-extent-back"
        "Mod+Minus" = "window-modify-primary-extent -0.1"
        "Mod+Equal" = "window-modify-primary-extent 0.1"

        "Mod+Ctrl+H" = "column-move-left"
        "Mod+Ctrl+L" = "column-move-right"
        "Mod+Ctrl+J" = "window-move-down"
        "Mod+Ctrl+K" = "window-move-up"
        "Mod+Ctrl+Left" = "column-move-left"
        "Mod+Ctrl+Right" = "column-move-right"
        "Mod+Ctrl+Down" = "window-move-down"
        "Mod+Ctrl+Up" = "window-move-up"
      '';

      programs.k9s = {
        enable = true;
        settings.k9s.skipLatestRevCheck = true;
      };
    };
  };

  users.groups.k3s = { };

  # 网络配置
  networking = {
    hostName = "cyprus"; # 主机名，设置好之后最好不要修改
    networkmanager = {
      enable = true;
      wifi.powersave = false;
    };
    firewall.interfaces."cni0".allowedTCPPorts = [
      6443
      10250
    ];
  };
  hardware = {
    cpu = {
      type = "intel";
    };
    gpu = {
      igpu = "intel";
      dgpu = "nvidia";
    };
    deviceType = "laptop";
    nvidia = {
      prime = {
        intelBusId = "PCI:0@0:2:0";
        nvidiaBusId = "PCI:1@0:0:0";
      };
      powerManagement = {
        enable = true;
        finegrained = true;
      };
    };
  };
  boot = {
    loader.limine.secureBoot.enable = true;
    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "nvme"
        "usbhid"
        "usb_storage"
        "sd_mod"
      ];
      luks = {
        devices."root" = {
          device = "/dev/disk/by-partlabel/root";
          allowDiscards = true;
          crypttabExtraOpts = [
            "fido2-device=auto"
            "tpm2-device=auto"
            "tpm2-measure-pcr=yes"
            "token-timeout=10s"
            "password-cache=no"
          ];
          # https://www.freedesktop.org/software/systemd/man/251/systemd-cryptenroll.html
          # systemd-cryptenroll --fido2-device=auto
        };
        devices."Games" = {
          device = "/dev/disk/by-partlabel/Games";
          allowDiscards = true;
        };
      };
    };
    kernelModules = [
      "kvm-intel"
      "ntsync"
    ];
    kernelPackages = pkgs.linuxPackages_xanmod_latest;
    kernelParams = [
      "transparent_hugepage=always"
      "rcutree.enable_rcu_lazy=1"
      "preempt=full"
    ];
    kernel.sysfs = {
      "kernel"."mm" = {
        "transparent_hugepage" = {
          "defrag" = "defer+madvise";
        };
        "khugepaged" = {
          "max_ptes_none" = 409;
        };
      };
    };
    kernel.sysctl."kernel.yama.ptrace_scope" = 0;
  };

  system = {
    stateVersion = "26.11";
  };

  fileSystems = {
    "/" = {
      device = "/dev/mapper/root";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "noatime"
        "subvol=@"
      ];
    };

    "/boot" = {
      device = "/dev/disk/by-label/BOOT";
      fsType = "vfat";
      options = [
        "fmask=0022"
        "dmask=0022"
      ];
    };

    "/home" = {
      device = "/dev/mapper/root";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "noatime"
        "subvol=@home"
      ];
    };

    "/nix" = {
      device = "/dev/mapper/root";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "noatime"
        "subvol=@nix"
      ];
    };

    "/run/media/mcseekeri/Games" = {
      device = "/dev/mapper/Games";
      fsType = "btrfs";
      options = [
        "compress=zstd"
        "noatime"
      ];
    };
  };

  services = {
    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
    };
    beesd.filesystems = {
      root = {
        spec = "LABEL=btrfs-root";
        hashTableSizeMB = 6144;
        verbosity = "crit";
        extraOptions = [
          "--loadavg-target"
          "12.0"
        ];
      };
      Games = {
        spec = "LABEL=Games";
        hashTableSizeMB = 2048;
        verbosity = "crit";
        extraOptions = [
          "--loadavg-target"
          "12.0"
        ];
      };
    };
    snapper.configs = {
      home = {
        SUBVOLUME = "/home";
        TIMELINE_CREATE = true;
        TIMELINE_CLEANUP = true;
        TIMELINE_LIMIT_HOURLY = 5;
        TIMELINE_LIMIT_DAILY = 7;
        TIMELINE_LIMIT_MONTHLY = 0;
        TIMELINE_LIMIT_YEARLY = 0;
      };
    };
    displayManager.noctalia-greeter = {
      enable = true;
      passwordlessSyncUsers = [ "mcseekeri" ];
      cursorTheme = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Classic";
      };
      settings = {
        cursor.size = 32;
        keyboard = {
          layout = "us";
          numlock = true;
        };
        session.default = "Umbriel";
        user.default = "mcseekeri";
      };
    };

    fwupd.enable = true;

    wivrn = {
      enable = true;
      highPriority = true;
      config.enable = true;
      steam.importOXRRuntimes = true;
      autoStart = true;
      openFirewall = true;
    };
    smartd.enable = true;

    k3s = {
      enable = true;
      extraFlags = [
        "--write-kubeconfig-mode=0640"
        "--write-kubeconfig-group=k3s"
      ];
    };

    restic.backups.cyprus = lib.mkResticBackup {
      repository = "s3:https://e948fb59c8aa2a756017549554f66d6a.r2.cloudflarestorage.com/cyprus";
      passwordFile = config.sops.secrets.restic_password.path;
      environmentFile = config.sops.secrets.restic_r2_env.path;
      paths = [
        "/home/mcseekeri/.omp/agent"
        "/home/mcseekeri/.ssh"
        "/home/mcseekeri/.gnupg"
        "/home/mcseekeri/.pki"
        "/home/mcseekeri/.cloudflared"
        "/home/mcseekeri/.wrangler"
        "/home/mcseekeri/.config/gh"
        "/home/mcseekeri/.config/rclone"
        "/home/mcseekeri/.config/sops"
        "/home/mcseekeri/.local/share/atuin"
        "/home/mcseekeri/.local/share/fcitx5"
        "/home/mcseekeri/.local/share/keyrings"
        "/home/mcseekeri/.local/share/kwalletd"
      ];
      exclude = [
        "**/cache/tiny-models/**"
        "**/cache/tiny-title-runtime/**"
        "**/rime/build*/**"
      ];
      onCalendar = "22:00";
      tag = "cyprus";
    };
  };

  systemd.services = {
    "beesd@root" = {
      wantedBy = lib.mkForce [ "ac.target" ];
      partOf = [ "ac.target" ];
      unitConfig.ConditionACPower = true;
      serviceConfig.TimeoutStopSec = "5min";
    };
    "beesd@Games" = {
      wantedBy = lib.mkForce [ "ac.target" ];
      partOf = [ "ac.target" ];
      unitConfig.ConditionACPower = true;
      serviceConfig.TimeoutStopSec = "5min";
    };
  };

  sops.secrets = {
    restic_password = {
      sopsFile = "${self}/secrets/hosts/cyprus/restic.yaml";
      key = "RESTIC_PASSWORD";
    };
    restic_r2_env = {
      sopsFile = "${self}/secrets/hosts/cyprus/restic.env";
      format = "dotenv";
      key = "";
    };
  };

  environment = {
    sessionVariables = {
      KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
      CUDA_PATH = "${pkgs.cudaPackages.cudatoolkit}";
    };
    systemPackages = [
      pkgs.cudaPackages.cudatoolkit
      pkgs.wayvr
      pkgs.monado-vulkan-layers
      pkgs.kubectl
      pkgs.kubernetes-helm
    ];
  };

  programs = {
    chromium.extraOpts = {
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;
      BrowserSignin = 0;
      ComponentUpdatesEnabled = false;
      DnsOverHttpsMode = "off";
      PasswordManagerEnabled = false;
      SafeBrowsingProtectionLevel = 0;
      SigninInterceptionEnabled = false;
      SyncDisabled = true;
      TranslateEnabled = false;
      WebRtcIPHandling = "default_public_interface_only";
    };
    wireshark = {
      enable = true;
      package = pkgs.wireshark;
      usbmon.enable = true;
      dumpcap.enable = true;
    };
  };
}
