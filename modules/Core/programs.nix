{
  config,
  lib,
  pkgs,
  self,
  ...
}:
{
  home-manager = {
    sharedModules = [ "${self}/modules/Home/git.nix" ];
  };

  services = {
    sysstat.enable = true;
    locate.enable = lib.mkDefault true;
    # gvfs.enable = true;
  };
  programs = {
    proxychains = {
      enable = lib.mkDefault true;
      package = pkgs.proxychains-ng;
      quietMode = true;
      chain.type = lib.mkDefault "dynamic";
      proxies = {
        geph = {
          enable = true;
          type = "socks5";
          host = "127.0.0.1";
          port = 9909;
        };
        clash = {
          enable = true;
          type = "socks5";
          host = "127.0.0.1";
          port = 7890;
        };
      };
    };
    nh = {
      enable = lib.mkDefault true;
      # clean.enable = true; # 和 nix.gc 不共存
    };
    bash.interactiveShellInit = lib.mkAfter ''
      enable -f ${pkgs.flyline}/lib/libflyline${pkgs.stdenv.hostPlatform.extensions.sharedLibrary} flyline
    '';
    fish = {
      enable = lib.mkDefault true; # 比 zsh 更好，可惜不兼容 bash
      useBabelfish = lib.mkDefault true; # 啥
      shellAliases = {
        proxy = "proxychains4 -q";
        cat = "bat";
      };
    };
    neovim = {
      enable = lib.mkDefault true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
    };
    git = {
      enable = lib.mkDefault true;
      package = if lib.hasGui config then pkgs.gitFull else pkgs.git;
      lfs.enable = true;
    };
    tmux = {
      enable = lib.mkDefault true;
      clock24 = true; # 显而易见
      aggressiveResize = true;
    };
    zoxide = {
      enable = lib.mkDefault true;
      flags = [ "--cmd cd" ];
    };
    gnupg.agent = {
      enable = true;
      enableExtraSocket = true;
    };
    bat.enable = lib.mkDefault true; # cat
    command-not-found.enable = lib.mkDefault false;
    iotop = {
      enable = true;
      package = lib.mkDefault pkgs.iotop-c;
    };
    iftop.enable = lib.mkDefault true;
    trippy.enable = lib.mkDefault true;
    bandwhich.enable = lib.mkDefault true;
    mtr.enable = lib.mkDefault true;
    sniffnet.enable = true;
    tcpdump.enable = lib.mkDefault true;
    mosh = {
      enable = lib.mkDefault true;
      openFirewall = true;
    };
    compsize.enable = lib.mkDefault (lib.hasBtrfs config);
    partition-manager.enable = lib.mkDefault (lib.hasGui config);
    vlc = lib.mkIf (lib.hasGui config) { enable = true; };
    chromium = lib.mkIf (lib.hasGui config) {
      enable = true;
      extraOpts = {
        AlternateErrorPagesEnabled = false;
        BackgroundModeEnabled = false;
        BlockThirdPartyCookies = true;
        ChromeVariations = 1;
        FeedbackSurveysEnabled = false;
        MetricsReportingEnabled = false;
        NetworkPredictionOptions = 2;
        PasswordLeakDetectionEnabled = false;
        PaymentMethodQueryEnabled = false;
        SearchSuggestEnabled = false;
        SpellCheckServiceEnabled = false;
        UrlKeyedAnonymizedDataCollectionEnabled = false;
        UserFeedbackAllowed = false;
      };
    };
  };
  environment = {
    enableAllTerminfo = true;
    localBinInPath = lib.mkDefault true;
    systemPackages =
      with pkgs;
      [
        # 基础必备
        curl
        wget
        wget2
        tree
        file
        which
        gnused
        gawk
        goawk
        jaq
        progress
        hexyl
        # inetutils
        busybox
        # 解压缩
        ouch # 一站式压缩解决方案
        unzip
        zip
        xz
        zstd
        p7zip
        gnutar
        unrar
        # 加解密
        age
        sops
        # 文件系统
        sshfs-fuse
        # Nix 相关
        nix-tree
        # 终端优化
        flyline
        killall
        dust
        gron
        procs
        zellij # tmux
        gping # ping
        fastfetch
        # 系统维护
        pciutils
        usbutils
        strace
        ltrace
        lsof
        (btop.override {
          rocmSupport = lib.isAttended config && lib.hasAmdGpu config;
          cudaSupport = lib.isAttended config && lib.hasNvidiaGpu config;
        })
        dua
        nmap
        socat
        dnsutils
        doggo
        iperf3
        iproute2
        conntrack-tools
        speedtest-go
        sysbench
        fio
        netcat-openbsd
      ]
      ++ lib.optionals config.programs.fish.enable [
        babelfish
        fishPlugins.autopair
        fishPlugins.done
        fishPlugins.tide
        fishPlugins.puffer
        fishPlugins.git-abbr
        fishPlugins.fish-you-should-use
      ]
      ++ lib.optionals (lib.hasBtrfs config) [ btrfs-progs ]
      ++ lib.optionals (lib.hasGui config) [
        # 桌面应用
        chromium
        # 开发环境
        gcc
        cmake
        kdePackages.kate
        vscodium
        go
        python3
        python3Packages.pip
        uv
        # 虚拟化
        distrobox
        distrobox-tui
        # 系统维护
        kdePackages.ksystemlog
        kdePackages.filelight
      ]
      ++ lib.optionals config.virtualisation.podman.enable [
        lazydocker
        podman-compose
      ];
  };

  nixpkgs = lib.mkIf (lib.hasGui config) { config.chromium.enableWideVine = true; };
}
