{
  config,
  pkgs,
  self,
  lib,
  osConfig,
  ...
}:
{
  imports = [
    "${self}/modules/Home/browser/librewolf.nix"
    "${self}/modules/Home/browser/chromium.nix"
    # "${self}/modules/Home/activitywatch.nix"
    "${self}/modules/Home/ai-tools.nix"
    "${self}/modules/Home/awesome-terminal.nix"
    "${self}/modules/Home/direnv.nix"
    "${self}/modules/Home/ghostty.nix"
    "${self}/modules/Home/kitty.nix"
    "${self}/modules/Home/niri"
    "${self}/modules/Home/noctalia"
    "${self}/modules/Home/vscode.nix"
    "${self}/modules/Home/prc.nix"
  ];

  home = {
    username = "mcseekeri";
    homeDirectory = "/home/mcseekeri";
    stateVersion = "26.11";

    packages = with pkgs; [
      # 桌面应用
      qq
      luciole
      wpsoffice-cn
      kdePackages.kleopatra
      anki-bin
      ayugram-desktop
      qbittorrent-enhanced
      pix
      kiwix
      peazip
      v2rayn
      spotify
      tor-browser
      monero-gui
      # 主题
      # 游戏娱乐
      vlc
      splayer-next
      scanmem
      bs-manager
      # 开发套件
      nixpkgs-review
      lucky-commit
      nodejs
      yarn-berry
      rustc
      clippy
      rustfmt
      rust-analyzer
      cargo-xwin
      ruff
      imhex
      libressl
      git-filter-repo
      mcp-nixos
      nixd
      nur.repos.trev.chrome-devtools-mcp
      nur.repos.MCSeekeri.workbuddy
      # 常用工具
      btrfs-assistant
      nix-diff
      ffmpeg-full
      nixos-anywhere
      restic
      cf
      xdg-terminal-exec
      (writeShellScriptBin "x-terminal-emulator" ''
        exec ${pkgs.nur.repos.MCSeekeri.tern}/bin/tern "$@"
      '')
    ];
    # ++ (lib.pipe kdePackages.sources [
    #   builtins.attrNames
    #   (builtins.map (n: kdePackages.${n}))
    #   (builtins.filter (pkg: !(pkg.meta.broken or false) && !(pkg.meta.insecure or false)))
    #   (builtins.filter (pkg:
    #     !(lib.elem pkg.pname [
    #       "neochat"
    #     ])
    #   ))
    # ]);
    # 安装整个 kdePackages 包组
    # 这个主意比看起来更糟糕……

    sessionVariables = {
      XCURSOR_THEME = "Bibata-Modern-Classic";
      XCURSOR_SIZE = "32";
      TERMINAL = "tern";
      BROWSER = "librewolf";
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    toolkit-accessibility = true;
  };

  systemd.user.services.at-spi-enabled = {
    Unit = {
      Description = "Enable AT-SPI accessibility on the session bus";
      After = [ "at-spi-dbus-bus.service" ];
      Requires = [ "at-spi-dbus-bus.service" ];
    };
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.systemd}/bin/busctl --user set-property org.a11y.Bus /org/a11y/bus org.a11y.Status IsEnabled b true";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = "dev.noctalia.luciole.desktop";

      "text/html" = "librewolf.desktop";
      "text/xml" = "librewolf.desktop";
      "application/xhtml+xml" = "librewolf.desktop";
      "x-scheme-handler/http" = "librewolf.desktop";
      "x-scheme-handler/https" = "librewolf.desktop";
      "x-scheme-handler/about" = "librewolf.desktop";
      "x-scheme-handler/unknown" = "librewolf.desktop";

      "text/plain" = "org.gnome.TextEditor.desktop";
      "text/markdown" = "org.gnome.TextEditor.desktop";
      "application/x-zerosize" = "org.gnome.TextEditor.desktop";
      "application/x-shellscript" = "org.gnome.TextEditor.desktop";

      "x-scheme-handler/mailto" = "thunderbird.desktop";
      "message/rfc822" = "thunderbird.desktop";
      "text/calendar" = "thunderbird.desktop";
      "text/x-vcard" = "thunderbird.desktop";

      "application/pdf" = "wps-office-pdf.desktop";
      "application/rtf" = "wps-office-wps.desktop";
      "text/rtf" = "wps-office-wps.desktop";
      "application/msword" = "wps-office-wps.desktop";
      "application/vnd.ms-word" = "wps-office-wps.desktop";
      "application/vnd.openxmlformats-officedocument.wordprocessingml.document" =
        "wps-office-wps.desktop";
      "application/vnd.ms-excel" = "wps-office-et.desktop";
      "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = "wps-office-et.desktop";
      "application/vnd.ms-powerpoint" = "wps-office-wpp.desktop";
      "application/vnd.openxmlformats-officedocument.presentationml.presentation" =
        "wps-office-wpp.desktop";
      "application/vnd.oasis.opendocument.text" = "writer.desktop";
      "application/vnd.oasis.opendocument.spreadsheet" = "calc.desktop";
      "application/vnd.oasis.opendocument.presentation" = "impress.desktop";
      "application/vnd.oasis.opendocument.graphics" = "draw.desktop";
      "application/vnd.oasis.opendocument.formula" = "math.desktop";
      "application/vnd.oasis.opendocument.base" = "base.desktop";

      "application/x-bittorrent" = "org.qbittorrent.qBittorrent.desktop";
      "x-scheme-handler/magnet" = "org.qbittorrent.qBittorrent.desktop";

      "audio/aac" = "mpv.desktop";
      "audio/flac" = "mpv.desktop";
      "audio/mp4" = "mpv.desktop";
      "audio/mpeg" = "mpv.desktop";
      "audio/ogg" = "mpv.desktop";
      "audio/opus" = "mpv.desktop";
      "audio/wav" = "mpv.desktop";
      "audio/webm" = "mpv.desktop";
      "audio/x-m4a" = "mpv.desktop";
      "audio/x-ms-wma" = "mpv.desktop";
      "video/3gpp" = "mpv.desktop";
      "video/mp2t" = "mpv.desktop";
      "video/mp4" = "mpv.desktop";
      "video/mpeg" = "mpv.desktop";
      "video/ogg" = "mpv.desktop";
      "video/quicktime" = "mpv.desktop";
      "video/webm" = "mpv.desktop";
      "video/x-flv" = "mpv.desktop";
      "video/x-matroska" = "mpv.desktop";
      "video/x-ms-wmv" = "mpv.desktop";
      "video/x-msvideo" = "mpv.desktop";

      "image/avif" = "pix.desktop";
      "image/bmp" = "pix.desktop";
      "image/gif" = "pix.desktop";
      "image/heic" = "pix.desktop";
      "image/heif" = "pix.desktop";
      "image/jpeg" = "pix.desktop";
      "image/jxl" = "pix.desktop";
      "image/png" = "pix.desktop";
      "image/svg+xml" = "pix.desktop";
      "image/tiff" = "pix.desktop";
      "image/vnd.microsoft.icon" = "pix.desktop";
      "image/webp" = "pix.desktop";
      "image/x-bmp" = "pix.desktop";
      "image/x-icon" = "pix.desktop";
      "image/x-tga" = "pix.desktop";

      "font/ttf" = "org.gnome.font-viewer.desktop";
      "font/otf" = "org.gnome.font-viewer.desktop";
      "font/woff" = "org.gnome.font-viewer.desktop";
      "font/woff2" = "org.gnome.font-viewer.desktop";

      "application/zip" = "peazip.desktop";
      "application/x-7z-compressed" = "peazip.desktop";
      "application/x-bzip2" = "peazip.desktop";
      "application/x-compressed-tar" = "peazip.desktop";
      "application/x-gzip" = "peazip.desktop";
      "application/x-rar" = "peazip.desktop";
      "application/x-tar" = "peazip.desktop";
      "application/x-xz" = "peazip.desktop";
      "application/x-zstd" = "peazip.desktop";

      "x-scheme-handler/steam" = "steam.desktop";
      "x-scheme-handler/steamlink" = "steam.desktop";
      "x-scheme-handler/obsidian" = "md.obsidian.Obsidian.desktop";
      "x-scheme-handler/spotify" = "spotify.desktop";
      "x-scheme-handler/discord" = "vesktop.desktop";
      "x-scheme-handler/tg" = "com.ayugram.desktop.desktop";
      "x-scheme-handler/tonsite" = "com.ayugram.desktop.desktop";
      "x-scheme-handler/element" = "element-desktop.desktop";
      "x-scheme-handler/io.element.desktop" = "element-desktop.desktop";
    };
  };

  xdg.configFile."xdg-terminal-exec/xdg-terminals.list".text = "so.stencil.tern.desktop\n";

  xdg.configFile."umbriel/config.toml".text = ''
    [include]
    files = [ "${pkgs.umbriel}/share/umbriel/config.toml" ]

    [include.optional]
    files = [ "${config.xdg.configHome}/umbriel/host.toml" ]

    [general]
    autostart = [ "noctalia", "fcitx5 -d", "tern daemon --login" ]
    xwayland_native_resolution = true

    [effects]
    max_fps = 60

    [appearance]
    prefer_no_csd = true
    border_width = 2
    corner_radius = 10

    [appearance.blur]
    enabled = true
    optimized = true
    passes = 3
    radius = 3
    noise = 0.02
    brightness = 0.9
    contrast = 0.9
    saturation = 1.1

    [[window_rule]]
    match.title = "^(画中画|Picture-in-Picture|Picture in picture)($| )"
    default_floating = true
    default_maximize = false
    default_position = { x = 20, y = 20, anchor = "bottom_right" }
  '';

  xdg.dataFile = {
    "fcitx5/rime/default.custom.yaml".text = ''
      patch:
        __include: rime_frost_suggestion:/
        schema_list:
          - schema: rime_frost
    '';
    "fcitx5/rime/rime_frost.custom.yaml".text = ''
      patch:
        menu/page_size: 9
        translator/packs: [zhwiki, moegirl]
        translator/max_homophones: 4
        translator/max_homographs: 2
        speller/algebra:
          - erase/^hm$/
          - erase/^m$/
          - erase/^n$/
          - erase/^ng$/
          - abbrev/^([a-z]).+$/$1/
          - abbrev/^([zcs]h).+$/$1/
          - derive/^([nl])ve$/$1ue/
          - derive/^([jqxy])u/$1v/
          - derive/^([nl])ue$/$1ve/
          - derive/^([jqxy])v/$1u/
        key_binder/bindings/+:
          - { when: paging, accept: comma, send: Page_Up }
          - { when: has_menu, accept: period, send: Page_Down }
          - { when: has_menu, accept: Up, send: Page_Up }
          - { when: has_menu, accept: Down, send: Page_Down }
    '';
  };

  gtk = {
    enable = true;

    theme = {
      name = "catppuccin-mocha-lavender-standard";
      package = pkgs.catppuccin-gtk.override {
        variant = "mocha";
        accents = [ "lavender" ];
      };
    };

    colorScheme = "dark";

    font = {
      name = "Sarasa UI SC";
      size = 16;
      package = pkgs.sarasa-gothic;
    };

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };

    cursorTheme = {
      name = "Bibata-Modern-Classic";
      package = pkgs.bibata-cursors;
      size = 32;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "kvantum";

    qt5ctSettings = {
      Appearance = {
        style = "kvantum";
        standard_dialogs = "default";
      };
      Fonts = {
        fixed = "\"Maple Mono Normal NF CN,16\"";
        general = "\"Sarasa UI SC,16\"";
      };
    };

    qt6ctSettings = {
      Appearance = {
        style = "kvantum";
        standard_dialogs = "default";
      };
      Fonts = {
        fixed = "\"Maple Mono Normal NF CN,16\"";
        general = "\"Sarasa UI SC,16\"";
      };
    };
  };

  services.flatpak.packages = [
    "com.parsecgaming.parsec"
    "com.dingtalk.DingTalk"
    "com.tencent.wemeet"
  ];

  programs = {
    home-manager.enable = true;

    bash.enable = true;
    cargo.enable = true;
    aria2 = {
      enable = true;
    };
    yt-dlp = {
      enable = true;
      settings = {
        output = "~/Downloads/%(title)s.%(ext)s";
      };
    };
    mangohud = lib.mkIf osConfig.programs.steam.enable {
      enable = true;
      settings = {
        vram = true;
        gpu_temp = true;
        cpu_temp = true;
        frame_timing = true;
      };
    };
    starship = {
      enable = true;
      presets = [ "catppuccin-powerline" ];
      settings = {
        add_newline = false;
        directory.truncation_length = 4;

        line_break.disabled = false;

        character = {
          success_symbol = "[](bold fg:green)";
          error_symbol = "[](bold fg:red)";
        };

        cmd_duration.show_notifications = false;
      };
    };
    zed-editor = {
      enable = true;
      enableMcpIntegration = true;
    };
    librewolf = {
      profiles = {
        user = {
          settings = {
            "identity.fxaccounts.enabled" = true;
            "privacy.clearOnShutdown_v2.browsingHistoryAndDownloads" = true; # 要留清白在人间……
            "privacy.clearOnShutdown_v2.formdata" = true;
            "places.history.enabled" = false;
          };
          extensions.packages = with pkgs.nur.repos.rycee.firefox-addons; [
            # https://discourse.nixos.org/t/firefox-extensions-with-home-manager/34108/4
            kiss-translator
            # aw-watcher-web
            private-relay
            bitwarden
            steam-database
          ];
        };
      };
    };
    chromium = {
      package = pkgs.chromium;
      extensions = [
        { id = "fpeoodllldobpkbkabpblcfaogecpndd"; } # Webrecoder
        { id = "pfnededegaaopdmhkdmcofjmoldfiped"; } # ZeroOmega
        { id = "chphlpgkkbolifaimnlloiipkdnihall"; } # OneTab
        { id = "mnjggcdmjocbbbhaepdhchncahnbgone"; } # SponsorBlock
        { id = "bpheenkkpfbnibpaigfbpgpdgegicnlk"; } # 我将如闪电般空降
        { id = "mafpmfcccpbjnhfhjnllmmalhifmlcie"; } # ...
        { id = "kdbmhfkmnlmbkgbabkdealhhbfhlmmon"; } # SteamDB
        { id = "nngceckbapebfimnlniiiahkandclblb"; } # BitWarden
      ];
    };
    vscodium = {
      package = pkgs.vscodium-fhs;
      profiles.default.extensions = with pkgs.vscode-marketplace; [
        activitywatch.aw-watcher-vscode
        dracula-theme.theme-dracula
        esbenp.prettier-vscode
        pinage404.nix-extension-pack
        usernamehw.errorlens
        vivaxy.vscode-conventional-commits
      ];
    };
    git = {
      settings = {
        user = {
          name = "MCSeekeri";
          email = "mcseekeri@outlook.com";
        };
        signing = {
          key = "3276666666666666!";
          signByDefault = true;
        };
        commit = {
          gpgsign = true;
        };
        tag = {
          gpgsign = true;
        };
      };
    };
    jujutsu = {
      enable = true;
      settings = {
        user = {
          name = "MCSeekeri";
          email = "mcseekeri@outlook.com";
        };
        signing = {
          backend = "gpg";
          key = "3276666666666666!";
        };
      };
    };
    fish = {
      enable = true; # 比 zsh 更好，可惜不兼容 bash
    };
    mpv = {
      enable = true;

      package = pkgs.mpv.override {
        scripts = with pkgs.mpvScripts; [
          modernz
          evafast
          thumbfast
          mpris
        ];
      };

      config = {
        osc = "no";
        osd-bar = "no";

        vo = "gpu-next";
        profile = "high-quality";

        slang = "zh,chi,zho,en";
        alang = "zh,chi,zho,en";
        sub-auto = "fuzzy";

        keep-open = "yes";
        #osd-bar = "no";
        #border = "no";
        #cursor-autohide = 1000;
      };
    };
    yazi = {
      enable = true;
      extraPackages = with pkgs; [
        bat
        chafa
        eza
        exiftool
        ffmpegthumbnailer
        file
        lazygit
        glow
        hexyl
        imagemagick
        jq
        mediainfo
        ouch
        p7zip
        poppler-utils
        sqlite
        rich-cli
        unrar
      ];
      settings = {
        mgr.show_hidden = true;
        preview.show_hidden = "yes";
        plugin = {
          prepend_preloaders = [
            {
              mime = "{audio,video,image}/*";
              run = "mediainfo";
            }
            {
              mime = "application/{subrip,postscript,illustrator,dvb.ait,vnd.adobe.illustrator,eps}";
              run = "mediainfo";
            }
            {
              url = "*.{ai,eps,ait}";
              run = "mediainfo";
            }
          ];
          prepend_previewers = [
            {
              mime = "{audio,video,image}/*";
              run = "mediainfo";
            }
            {
              mime = "application/{subrip,postscript,illustrator,dvb.ait,vnd.adobe.illustrator,eps}";
              run = "mediainfo";
            }
            {
              url = "*.{ai,eps,ait}";
              run = "mediainfo";
            }
            {
              url = "*.csv";
              run = "rich-preview";
            }
            {
              url = "*.ipynb";
              run = "rich-preview";
            }
            {
              url = "*.json";
              run = "rich-preview";
            }
            {
              url = "*.md";
              run = "rich-preview";
            }
            {
              url = "*.rst";
              run = "rich-preview";
            }
          ];
        };
      };
      keymap.mgr.prepend_keymap = [
        {
          on = [
            "g"
            "c"
          ];
          run = "plugin vcs-files";
          desc = "显示版本控制变更";
        }
        {
          on = [
            "g"
            "i"
          ];
          run = "plugin lazygit";
          desc = "启动 Lazygit";
        }
      ];
      plugins = {
        git = {
          package = pkgs.yaziPlugins.git;
          setup = true;
          settings.order = 1500;
        };
        inherit (pkgs.yaziPlugins) lazygit;
        inherit (pkgs.yaziPlugins) piper;
        inherit (pkgs.yaziPlugins) rich-preview;
        inherit (pkgs.yaziPlugins) vcs-files;
        inherit (pkgs.yaziPlugins) zoom;
        inherit (pkgs.yaziPlugins) sudo;
        inherit (pkgs.yaziPlugins) ouch;
        inherit (pkgs.yaziPlugins) mount;
        inherit (pkgs.yaziPlugins) duckdb;
        inherit (pkgs.yaziPlugins) mediainfo;
      };
    };

    thunderbird = {
      enable = true;
    };
    plasma = lib.mkIf osConfig.services.desktopManager.plasma6.enable {
      enable = true;
      overrideConfig = true;
      input = {
        touchpads = [
          {
            disableWhileTyping = true;
            enable = true;
            middleButtonEmulation = true;
            naturalScroll = true;
            tapToClick = true;
            name = "ELAN0001:00 04F3:327E Touchpad";
            productId = "327e";
            vendorId = "04f3";
          }
        ];
      };
      workspace = {
        colorScheme = "BreezeDark";
        wallpaper = pkgs.fetchurl {
          url = "https://github.com/MCSeekeri/storage/raw/main/wallpaper/ahh_a_snake.jpg";
          sha256 = "1gifgvnp5dr0hzj1nif5448jd4vclppnfw1msvxyicb4m1k1hibm";
        };
        cursor.size = 36;
        splashScreen.theme = "Lain"; # I am falling, I am fading, I have lost it all
      };
      panels = [
        # ~/.config/plasma-org.kde.plasma.desktop-appletsrc
        {
          location = "bottom";
          widgets = [
            {
              name = "org.kde.plasma.kickoff";
              config = {
                General = {
                  icon = "planetkde";
                  alphaSort = true;
                };
              };
            }
            "org.kde.plasma.pager"
            {
              iconTasks = {
                launchers = [
                  "applications:org.kde.dolphin.desktop"
                  "applications:so.stencil.tern.desktop"
                  "applications:librewolf.desktop"
                ];
              };
            }
            {
              name = "org.kde.plasma.systemmonitor.cpu";
              config = {
                Appearance.title = "总 CPU 使用率";
                Appearance.chartFace = "org.kde.ksysguard.piechart";
                Sensors = {
                  highPrioritySensorIds = [ "cpu/all/usage" ];
                  totalSensors = [ "cpu/all/usage" ];
                };
                SensorColors."cpu/all/usage" = "89,194,255";
              };
            }
            {
              name = "org.kde.plasma.systemmonitor.memory";
              config = {
                Appearance.title = "内存使用率";
                Appearance.chartFace = "org.kde.ksysguard.piechart";
                Sensors = {
                  highPrioritySensorIds = [ "memory/physical/used" ];
                  totalSensors = [ "memory/physical/usedPercent" ];
                };
                SensorColors."memory/physical/used" = "89,194,255";
              };
            }
            {
              name = "org.kde.plasma.systemmonitor.diskactivity";
              config = {
                Appearance.title = "磁盘活动";
                Appearance.chartFace = "org.kde.ksysguard.textonly";
                Sensors.highPrioritySensorIds = [
                  "disk/all/write"
                  "disk/all/read"
                ];
                SensorColors = {
                  "disk/all/write" = "89,194,255";
                  "disk/all/read" = "255,150,89";
                };
              };
            }
            {
              name = "org.kde.plasma.systemmonitor.net";
              config = {
                Appearance.title = "网络速度";
                Appearance.chartFace = "org.kde.ksysguard.textonly";
                Sensors.highPrioritySensorIds = [
                  "network/all/download"
                  "network/all/upload"
                ];
                SensorColors = {
                  "network/all/download" = "89,194,255";
                  "network/all/upload" = "255,150,89";
                };
              };
            }
            "org.kde.plasma.marginsseparator"
            {
              systemTray.items = {
                shown = [
                  "org.kde.plasma.battery"
                  "org.kde.plasma.bluetooth"
                  "org.kde.plasma.volume"
                  "org.kde.plasma.networkmanagement"
                  "org.kde.plasma.notifications"
                ];
              };
            }
            {
              digitalClock = {
                calendar.firstDayOfWeek = "monday";
                time.format = "24h";
                time.showSeconds = "always";
              };
            }
            "org.kde.plasma.showdesktop"
          ];
          height = 68;
        }
      ];
      kwin = {
        virtualDesktops.number = 2;
        virtualDesktops.rows = 2;
      };
      powerdevil = {
        battery = {
          dimDisplay = {
            idleTimeout = 60;
          };
          turnOffDisplay = {
            idleTimeout = 180;
            idleTimeoutWhenLocked = 60;
          };
          autoSuspend.idleTimeout = 180;
        };
      };
      kscreenlocker = {
        timeout = 2;
      };
      configFile = {
        kcminputrc."Mouse" = {
          "X11LibInputXAccelProfileFlat" = true;
          "XLbInptPointerAcceleration" = 0.4;
        };
        kdeglobals = {
          "KDE"."AnimationDurationFactor" = 0.25;
          "DialogIcons"."Size" = 48;
          "DirSelect Dialog"."DirSelectDialog Size" = "1292,596";
          "General" = {
            "TerminalApplication" = "tern";
            "TerminalService" = "so.stencil.tern.desktop";
          };
          "GeileDialog Settings"."Sort directories first" = true;
          "KFileDialog Settings" = {
            "Sort hidden files last" = false;
            "Sort reversed" = false;
            "View Style" = "DetailTree";
            "Allow Expansion" = true;
            "Show Inline Previews" = false;
            "Show Preview" = true;
            "Show Speedbar" = true;
            "Show hidden files" = true;
            "Sort by" = "Date";
          };
          "KFgins"."baloosearchEnabled" = true;
        };
        kiorc."Confirmations" = {
          "ConfirmDelete" = true;
          "ConfirmEmptyTrash" = true;
        };
        kiorc."Executable scripts"."behaviourOnLaunch" = "execute";
        klipperrc."General" = {
          "IgnoreImages" = false;
          "MaxClipItems" = 150;
        };
        krunnerrc = {
          "PlasmaRunnerManager"."migrated" = true;
          "Pluneral"."XftSubPixel" = "rgb";
        };
        kwinrc."Xwayland" = {
          "Scale" = 1.25;
          "XwaylandEavesdrops" = "Modifiers";
        };
        plasmaparc."General"."RaiseMaximumVolume" = true;
      };
    };
    noctalia.settings = {
      accessibility.ui_scale = 1.25;
      theme = {
        mode = "dark";
        source = "builtin";
        builtin = "Catppuccin";
      };
      audio = {
        enable_overdrive = true;
        enable_sounds = true;
      };
      bar = {
        order = [ "main" ];
        main = {
          background_opacity = 0.5;
          contact_shadow = false;
          end = [
            "privacy"
            "notifications"
            "tray"
            "inbox"
            "indicator"
            "network"
            "bluetooth"
            "input_volume"
            "volume"
            "battery"
            "power_profile"
            "session"
          ];
          margin_edge = 0;
          margin_ends = 0;
          margin_h = 24;
          margin_v = 12;
          padding = 16;
          radius = 0;
          scale = 2.0;
          shadow = false;
          start = [
            "workspaces"
            "cat"
            "media"
            "audio_visualizer"
            "lyrics"
            "launcher"
            "screenshot"
          ];
          thickness = 46;
          center = [
            "clock"
            "weather"
          ];
        };
      };
      brightness.enable_ddcutil = true;
      dock = {
        active_monitor_only = true;
        auto_hide = true;
        background_opacity = 0.85;
        enabled = true;
        icon_size = 64;
        launcher_position = "start";
        show_dots = true;
        reserve_space = false;
      };

      nightlight.enabled = true;

      idle = {
        behavior_order = [
          "lock"
          "screen-off"
          "suspend"
        ];
        behavior = {
          lock = {
            action = "lock";
            enabled = true;
            timeout = 60;
          };
          screen-off = {
            action = "screen_off";
            enabled = true;
            timeout = 65;
          };
          suspend = {
            action = "suspend";
            enabled = false;
            lock_before_suspend = true;
            timeout = 900;
          };
        };
      };

      notification = {
        background_opacity = 0.9;
        layer = "overlay";
      };
      osd.background_opacity = 0.9;
      plugins.enabled = [
        "noctalia/bongocat"
        "rxtsel/portctl"
        "hy4ri/github-notifications"
        "h465855hgg/lyrics"
      ];
      shell = {
        font_family = "Sarasa UI SC";
        app_icon_color = "error";
        corner_radius_scale = 1.2;
        clipboard_auto_paste = "off";
        lang = "zh-Hans";
        launch_apps_as_systemd_services = true;
        umbriel_audio_provider_enabled = true;
        umbriel_overview_close_on_launch_enabled = true;
        umbriel_overview_type_to_launch_enabled = true;
        password_style = "random";
        polkit_agent = true;
        screen_time_enabled = true;
        settings_show_advanced = true;
        ui_scale = 1.25;
        screenshot = {
          annotate = true;
          confirm_region = true;
        };
        settings_window_translucent = true;
        telemetry_enabled = true;
        panel = {
          control_center_placement = "floating";
          launcher_placement = "attached";
          launcher_position = "auto";
          launcher_session_search = true;
          transparency_mode = "glass";
        };
        screen_corners.enabled = true;
        show_location = false;
      };

      backdrop = {
        enabled = true;
      };

      wallpaper = {
        transition_on_startup = true;
      };

      widget = {
        active_window.title_scroll = "always";
        audio_visualizer = {
          capsule = false;
          centered = false;
          mirrored = false;
          bands = 32;
          color_1 = "tertiary";
          color_2 = "error";
        };
        battery = {
          display_mode = "graphic";
          hide_when_full = true;
          hide_when_plugged = true;
          show_label = false;
          warning_threshold = 30;
        };
        bluetooth.hide_when_no_connected_device = true;
        cat = {
          audio_spectrum = true;
          tappy_mode = true;
          type = "noctalia/bongocat:cat";
        };
        clock.format = "{:%x %H:%M}";
        date.format = "{:%F}";
        inbox = {
          hide_when_zero = true;
          type = "hy4ri/github-notifications:inbox";
        };
        indicator.type = "rxtsel/portctl:indicator";
        input_volume.mute_color = "on_surface";
        lock_keys = {
          display = "full";
          show_scroll_lock = true;
        };
        lyrics = {
          double_line_height_budget = 23;
          hide_when_no_lyrics = true;
          hide_when_paused = true;
          marquee_speed = 32;
          secondary_font_size = 13;
          scroll_mode = "static";
          show_cover = false;
          show_glyph = false;
          type = "h465855hgg/lyrics:lyrics";
        };
        media = {
          album_art_only = true;
          hide_when_no_media = true;
          title_scroll = "on_hover";
        };
        network = {
          capsule = false;
          show_label = false;
        };
        notifications.hide_when_no_unread = true;
        power_profiles.capsule = false;
        privacy.hide_inactive = true;
        tray = {
          drawer = true;
          match_adjacent_spacing = true;
        };
        weather.show_condition = false;
        workspaces = {
          hide_when_empty = true;
          minimal = true;
        };
      };
    };
    vesktop = {
      enable = true;
      vencord.useSystem = true;
    };
    obsidian = {
      enable = true;
      cli.enable = true;
    };
    element-desktop.enable = true;
    libreoffice = {
      enable = true;
      package = pkgs.libreoffice-qt;
    };
    pnpm.enable = true;
    bun.enable = true;
    gradle.enable = true;
    rclone.enable = true;
  };
}
