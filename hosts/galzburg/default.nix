{
  config,
  inputs,
  lib,
  pkgs,
  self,
  modulesPath,
  ...
}:
{
  imports = [
    ./disko-config.nix
    (modulesPath + "/profiles/qemu-guest.nix")

    "${self}/modules/Core"

    "${self}/modules/Services/archisteamfarm.nix"
    "${self}/modules/Services/cloudflared.nix"
    "${self}/modules/Services/cowrie.nix"
    "${self}/modules/Services/caddy.nix"
    "${self}/modules/Services/caddy-iis"
    "${self}/modules/Services/davis.nix"
    # "${self}/modules/Services/gradient.nix"
    "${self}/modules/Services/misskey.nix"
    "${self}/modules/Services/niks3.nix"
    "${self}/modules/Services/openlist.nix"
    "${self}/modules/Services/privatebin.nix"
    "${self}/modules/Services/rsshub.nix"
    "${self}/modules/Services/vaultwarden.nix"
    "${self}/modules/Services/xray.nix"

    "${self}/users/remote"

    inputs.nur.legacyPackages.x86_64-linux.repos.MCSeekeri.nixosModules.luker
  ];

  networking = {
    hostName = "galzburg";
    firewall = {
      allowedTCPPorts = [
        22 # 兵者，诡道也。
        23
        80
        443
      ];
      allowedUDPPorts = [ 443 ];
      logRefusedConnections = false;
    };

    wireguard.interfaces.warp0 = {
      privateKeyFile = config.sops.secrets.warp_private_key.path;
      ips = [
        "172.16.0.2/32"
        "2606:4700:110:8a9c:9c1d:6547:d170:460b/128"
      ];
      mtu = 1280;
      allowedIPsAsRoutes = false;
      peers = [
        {
          publicKey = "bmXOC+F1FxEMF9dyiK2H5/1SUtzH0JuVo51h2wPfgyo="; # 全 Warp 一致
          allowedIPs = [
            "0.0.0.0/0"
            "::/0"
          ];
          endpoint = "162.159.192.1:2408";
          persistentKeepalive = 25;
        }
      ];
    };
  };

  users = {
    groups.usque = { };
    users.usque = {
      isSystemUser = true;
      group = "usque";
    };
  };

  systemd.services.usque = {
    description = "usque MASQUE client (WARP over HTTP/3)";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    serviceConfig = lib.serviceHardening {
      ExecStart = "${pkgs.usque}/bin/usque socks -b 127.0.0.1 -p 1080 -c ${config.sops.secrets.usque_config.path}";
      User = "usque";
      Group = "usque";
      Restart = "always";
      RestartSec = "5s";
    };
    wantedBy = [ "multi-user.target" ];
  };

  systemd.services.changedetection-io.serviceConfig = lib.serviceHardening { };

  hardware = {
    cpu.type = "qemu";
    deviceType = "server";
    enableAllFirmware = false;
  };

  boot = {
    kernelModules = [
      "veth"
      "bridge"
      "br_netfilter"
      "nf_tables"
      "nf_conntrack"
      "overlay"
    ];
    kernel.sysctl = {
      "net.core.netdev_max_backlog" = lib.mkForce 32768;
      "net.core.optmem_max" = lib.mkForce 131072;
      "net.core.rmem_max" = lib.mkForce 134217728;
      "net.core.somaxconn" = lib.mkForce 16384;
      "net.core.wmem_max" = lib.mkForce 134217728;
      "fs.file-max" = 2097152;
      "net.ipv4.tcp_max_syn_backlog" = 16384;
      "net.ipv4.udp_rmem_min" = lib.mkForce 32768;
      "net.ipv4.udp_wmem_min" = lib.mkForce 32768;
      "net.ipv4.tcp_rmem" = lib.mkForce "4096 262144 134217728";
      "net.ipv4.tcp_wmem" = lib.mkForce "4096 262144 134217728";
      "net.netfilter.nf_conntrack_max" = 262144;
    };
    loader = {
      grub = {
        enable = true;
      };
      limine = {
        enable = false;
      };
    };
  };

  nixpkgs.overlays = [ (final: _prev: { luker = final.nur.repos.MCSeekeri.luker; }) ];

  nix = {
    gc = {
      options = "--delete-older-than 2d";
    };
    settings = {
      max-jobs = 32;
      cores = 4;
    };
    buildMachines = [
      {
        hostName = "ThinkStation2";
        system = "x86_64-linux";
        protocol = "ssh-ng";
        maxJobs = 32;
        speedFactor = 8;
        supportedFeatures = [
          "nixos-test"
          "benchmark"
          "big-parallel"
          "kvm"
          "gccarch-x86-64-v4"
          "gccarch-x86-64-v3"
          "gccarch-x86-64-v2"
        ];
      }
    ];
  };

  system = {
    stateVersion = "26.11";
  };

  sops = {
    secrets = {
      masterKey = {
        sopsFile = "${self}/secrets/hosts/galzburg/meilisearch.yaml";
        key = "masterKey";
      };
      openlist_env = {
        sopsFile = "${self}/secrets/hosts/galzburg/openlist.env";
        format = "dotenv";
        owner = "openlist";
        group = "openlist";
        mode = "0440";
        key = "";
      };
      acme = {
        sopsFile = "${self}/secrets/hosts/galzburg/acme.env";
        format = "dotenv";
        key = "";
      };
      vaultwarden_env = {
        sopsFile = "${self}/secrets/hosts/galzburg/vaultwarden.env";
        format = "dotenv";
        key = "";
        owner = "vaultwarden";
        group = "vaultwarden";
        mode = "0440";
      };
      restic_password = {
        sopsFile = "${self}/secrets/hosts/galzburg/restic.yaml";
        key = "RESTIC_PASSWORD";
      };
      davis_admin_password = {
        sopsFile = "${self}/secrets/hosts/galzburg/davis.yaml";
        key = "admin_password";
      };
      davis_app_secret = {
        sopsFile = "${self}/secrets/hosts/galzburg/davis.yaml";
        key = "app_secret";
      };
      changedetection_salted_pass.sopsFile = "${self}/secrets/hosts/galzburg/changedetection.yaml";
      restic_r2_env = {
        sopsFile = "${self}/secrets/hosts/galzburg/restic.env";
        format = "dotenv";
        key = "";
      };
      warp_private_key.sopsFile = "${self}/secrets/hosts/galzburg/xray.yaml";
      usque_config = {
        sopsFile = "${self}/secrets/hosts/galzburg/xray.yaml";
        key = "usque-config";
        owner = "usque";
        group = "usque";
        mode = "0400";
      };
      rsshub_env = {
        sopsFile = "${self}/secrets/hosts/galzburg/rsshub.env";
        format = "dotenv";
        key = "";
        restartUnits = [ "rsshub.service" ];
      };
    };
    templates = {
      "changedetection_env" = {
        content = "SALTED_PASS='${config.sops.placeholder.changedetection_salted_pass}'";
        restartUnits = [ "changedetection-io.service" ];
      };
    };
  };

  security = {
    lockKernelModules = true;
    protectKernelImage = true;
    acme = {
      acceptTerms = true;
      defaults = {
        email = "mcseekeri@outlook.com";
        keyType = "ec384";
        dnsProvider = "cloudflare";
        environmentFile = config.sops.secrets.acme.path;
        extraLegoFlags = [ "--dns.propagation.disable-rns" ];
      };
    };
  };

  sops.templates."xray-${config.networking.hostName}-config.json" = {
    content = builtins.toJSON {
      log = {
        access = "none";
        loglevel = "warning";
        maskAddress = "half";
      };
      dns = {
        servers = [
          "https://1.1.1.1/dns-query"
          "https://1.0.0.1/dns-query"
          "https://8.8.8.8/dns-query"
        ];
      };
      inbounds = [
        {
          tag = "vless-xhttp";
          listen = "127.0.0.1";
          port = 30101;
          protocol = "vless";
          settings = {
            clients = [
              {
                id = config.sops.placeholder."xray-uuid";
                email = "galzburg@xhttp";
              }
            ];
            decryption = config.sops.placeholder."xray-vless-decryption";
          };
          sniffing = {
            enabled = true;
            destOverride = [
              "http"
              "tls"
              "quic"
            ];
            routeOnly = true;
          };
          streamSettings = {
            sockopt = {
              trustedXForwardedFor = [ "X-Forwarded-For" ];
            };
            network = "xhttp";
            xhttpSettings = {
              path = "/static";
              xPaddingObfsMode = true;
              xPaddingMethod = "tokenish";
              xPaddingPlacement = "queryInHeader";
              xPaddingHeader = "X-Signature";
              xPaddingKey = "sig";
              sessionIDPlacement = "query";
              sessionIDKey = "id";
              seqPlacement = "query";
              seqKey = "part";
            };
          };
        }
        {
          tag = "vless-xhttp-direct";
          listen = "127.0.0.1";
          port = 30102;
          protocol = "vless";
          settings = {
            clients = [
              {
                id = config.sops.placeholder."xray-uuid";
                email = "galzburg@xhttp-direct";
              }
            ];
            decryption = config.sops.placeholder."xray-vless-decryption";
          };
          sniffing = {
            enabled = true;
            destOverride = [
              "http"
              "tls"
              "quic"
            ];
            routeOnly = true;
          };
          streamSettings = {
            sockopt = {
              trustedXForwardedFor = [ "X-Forwarded-For" ];
            };
            network = "xhttp";
            xhttpSettings = {
              path = "/storage";
              xPaddingObfsMode = true;
              xPaddingMethod = "tokenish";
              xPaddingPlacement = "queryInHeader";
              xPaddingHeader = "X-Signature";
              xPaddingKey = "sig";
              sessionIDPlacement = "query";
              sessionIDKey = "id";
              seqPlacement = "query";
              seqKey = "part";
            };
          };
        }
      ];
      observatory = {
        subjectSelector = [
          "warp"
          "usque"
        ];
        probeUrl = "http://cp.cloudflare.com/generate_204";
        probeInterval = "15s";
        enableConcurrency = true;
      };
      routing = {
        domainStrategy = "IPIfNonMatch";
        balancers = [
          {
            tag = "auto";
            selector = [
              "warp"
              "usque"
            ];
            fallbackTag = "direct";
            strategy = {
              type = "leastPing";
            };
          }
        ];
        rules = [
          {
            # 容易被大公司用 DMCA 击落
            type = "field";
            protocol = [ "bittorrent" ];
            outboundTag = "block";
          }
          {
            type = "field";
            port = 25;
            outboundTag = "block";
          }
          {
            type = "field";
            domain = [ "geosite:private" ];
            outboundTag = "block";
          }
          {
            type = "field";
            ip = [ "geoip:private" ];
            outboundTag = "block";
          }
          {
            type = "field";
            inboundTag = [ "vless-xhttp-direct" ];
            network = "tcp,udp";
            outboundTag = "direct";
          }
          {
            type = "field";
            port = 53;
            balancerTag = "auto";
          }
          {
            type = "field";
            domain = [ "geosite:cn" ];
            outboundTag = "block";
          }
          {
            type = "field";
            ip = [ "geoip:cn" ];
            outboundTag = "block";
          }
          {
            type = "field";
            network = "tcp,udp";
            balancerTag = "auto";
          }
        ];
      };
      outbounds = [
        {
          protocol = "freedom";
          tag = "warp";
          streamSettings = {
            sockopt = {
              interface = "warp0";
              domainStrategy = "UseIP";
            };
          };
        }
        {
          protocol = "socks";
          tag = "usque";
          settings = {
            servers = [
              {
                address = "127.0.0.1";
                port = 1080;
              }
            ];
          };
        }
        {
          protocol = "freedom";
          tag = "direct";
        }
        {
          protocol = "blackhole";
          tag = "block";
        }
      ];
    };
    restartUnits = [ "xray.service" ];
  };

  services = {
    # 单车单车，异乡的温柔
    openssh.ports = [ 16489 ];
    # 偷车偷车，像江水东流

    journald.settings.Journal = {
      SystemMaxUse = "64M";
      SystemMaxFileSize = "8M";
      SystemMaxFiles = 8;
      MaxRetentionSec = "14day";
      RateLimitIntervalSec = "30s";
      RateLimitBurst = 2000;
    };
    fail2ban = {
      maxretry = lib.mkForce 3;
      bantime = "12h";
      bantime-increment = {
        enable = true;
        maxtime = "7d";
      };
    };

    beszel = {
      hub = {
        enable = true;
        environment = {
          APP_URL = "https://beszel.mcseekeri.com";
          CHECK_UPDATES = "false";
        };
      };
    };

    nginx.enable = lib.mkForce false;
    changedetection-io = {
      enable = true;
      behindProxy = true;
      baseURL = "https://watch.mcseekeri.com";
      environmentFile = config.sops.templates."changedetection_env".path;
    };
    openlist = {
      enable = true;
      instances = {
        openlist = {
          domain = "pan.mcseekeri.com";
          port = 25478;
          caddyExtraConfig = ''
            ${config.services.caddy.iisCamouflage.fragment}

            handle /static* {
              reverse_proxy h2c://127.0.0.1:30101 {
                header_up X-Forwarded-For {http.vars.client_ip}
                flush_interval -1
                stream_close_delay 5m
              }
            }

            handle /storage* {
              reverse_proxy h2c://127.0.0.1:30102 {
                header_up X-Forwarded-For {http.vars.client_ip}
                flush_interval -1
                stream_close_delay 5m
              }
            }
          '';
        };
        openlist-sciadv = {
          domain = "drive.sci-adv.org";
          port = 25479;
          dbTablePrefix = "openlist_sciadv_";
          meilisearchIndex = "openlist_sciadv";
        };
      };
    };

    misskey = {
      settings = {
        url = "https://mcseekeri.com";
        fulltextSearch.provider = "meilisearch";
        deliverJobConcurrency = 16;
        inboxJobConcurrency = 8;
        relationshipJobConcurrency = 8;
        deliverJobPerSec = 16;
        inboxJobPerSec = 8;
        relationshipJobPerSec = 16;
        maxFileSize = 67108864;
      };
      meilisearch.keyFile = "/run/credentials/misskey.service/meili-key";
    };

    redis.servers.misskey.settings = {
      maxmemory = "512mb";
    };
    meilisearch.settings.max_indexing_memory = "256 MiB";

    luker = {
      enable = true;
      configFile = "/var/lib/Luker/sillytavern.yaml";
    };

    restic.backups = {
      galzburg = lib.mkResticBackup {
        repository = "s3:https://e948fb59c8aa2a756017549554f66d6a.r2.cloudflarestorage.com/galzburg";
        passwordFile = config.sops.secrets.restic_password.path;
        environmentFile = config.sops.secrets.restic_r2_env.path;
        paths = [
          "/var/lib/Luker"
          "/var/backup"
          "/var/lib/ntfy-sh"
          "/var/lib/archisteamfarm"
          "/var/lib/davis"
          "/var/lib/misskey"
        ];
        exclude = [
          "/var/lib/Luker/data/_cache"
          "/var/lib/Luker/data/_webpack"
          "/var/lib/Luker/data/_errors"
          "/var/lib/Luker/data/_css"
          "/var/lib/Luker/data/_storage"
          "/var/lib/Luker/data/_uploads"
          "/var/lib/Luker/data/diagnostic-reports"
          "/var/lib/Luker/data/access.log"
          "/var/lib/Luker/data/content.log*"
          "/var/lib/Luker/data/default-user/thumbnails"
          "/var/lib/Luker/extensions/third-party/*/.git"
          "*.map"
          "/var/backup/postgresql/all.prev.sql*"
          "/var/lib/davis/var/cache"
        ];
        tag = "galzburg";
      };
    };

    privatebin.group = "caddy";

    rsshub = {
      redis.port = 6380;
      settings = {
        SUFFIX = " · rss.mcseekeri.com";
        MASTODON_API_HOST = "mastodon.social";
        MASTODON_API_ACCT_DOMAIN = "mastodon.social";
      };
    };
    redis.servers.rsshub.settings = {
      maxmemory = "64mb";
      "maxmemory-policy" = "allkeys-lru";
    };

    davis = {
      hostname = "dav.mcseekeri.com";
      nginx = null;
      poolConfig."listen.group" = "caddy";
      adminPasswordFile = config.sops.secrets.davis_admin_password.path;
      appSecretFile = config.sops.secrets.davis_app_secret.path;
    };

    ntfy-sh = {
      enable = true;
      settings = {
        base-url = "https://ntfy.mcseekeri.com";
        listen-http = "127.0.0.1:2586";
        behind-proxy = true;
        cache-duration = "72h";
        cache-startup-queries = ''
          pragma journal_mode = WAL;
          pragma synchronous = normal;
          pragma temp_store = memory;
          pragma busy_timeout = 15000;
        '';
        auth-default-access = "deny-all";
        enable-login = true;
        require-login = true;
        auth-users = [ "mcseekeri:$2a$10$eNDiY5fPdV2jDb5QcAF6cOdEDudQ4Lek525XoyKn5K8s.L2WlB9LS:admin" ];
        auth-access = [
          "*:pub-*:rw"
          "*:codec-*:wo"
        ];
      };
    };

    # H2 限速多，H3 多限速
    # QUIC 和 IPv6 全面普及的世界，你在哪……

    caddy = {
      iisCamouflage = {
        excludeHosts = [ "mcseekeri.com" ];
      };
      globalConfig = ''
        servers {
          trusted_proxies static 127.0.0.1/8 ::1 173.245.48.0/20 103.21.244.0/22 103.22.200.0/22 103.31.4.0/22 141.101.64.0/18 108.162.192.0/18 190.93.240.0/20 188.114.96.0/20 197.234.240.0/22 198.41.128.0/17 162.158.0.0/15 104.16.0.0/13 104.24.0.0/14 172.64.0.0/13 131.0.72.0/22 2400:cb00::/32 2606:4700::/32 2803:f800::/32 2405:b500::/32 2405:8100::/32 2a06:98c0::/29 2c0f:f248::/32
          trusted_proxies_strict
          client_ip_headers CF-Connecting-IP X-Forwarded-For
        }
      '';
      virtualHosts = config.services.caddy.iisCamouflage.transform (
        lib.mapAttrs
          (
            name: v:
            v
            // {
              useACMEHost = name;
              logFormat = lib.mkForce "output discard";
            }
          )
          {
            "mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                reverse_proxy 127.0.0.1:3000
              '';
            };
            "niks3.mcseekeri.com" = {
              extraConfig = ''
                reverse_proxy 127.0.0.1:5751
              '';
            };
            "paste.mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                root * ${config.services.privatebin.package}
                file_server
                php_fastcgi unix/${config.services.phpfpm.pools.privatebin.socket}
              '';
            };
            "vault.mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                reverse_proxy 127.0.0.1:8222 {
                  header_up X-Real-IP {http.vars.client_ip}
                }
              '';
            };
            "st.mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                reverse_proxy 127.0.0.1:25480
              '';
            };
            "ea-app.mcseekeri.com" = {
              extraConfig = ''
                handle /storage* {
                  reverse_proxy h2c://127.0.0.1:30102 {
                    header_up X-Forwarded-For {http.vars.client_ip}
                    flush_interval -1
                    stream_close_delay 5m
                  }
                }

                handle /static* {
                  reverse_proxy h2c://127.0.0.1:30101 {
                    header_up X-Forwarded-For {http.vars.client_ip}
                    flush_interval -1
                    stream_close_delay 5m
                  }
                }

                handle /pages/* {
                  root * /var/lib/caddy/www
                  file_server
                }

                ${config.services.caddy.iisCamouflage.site}
              '';
            };
            "dav.mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                root * ${config.services.davis.package}/public
                file_server
                php_fastcgi unix/${config.services.phpfpm.pools.davis.socket}

                # CalDAV/CardDAV 自动发现
                @wellknown path /.well-known/caldav /.well-known/carddav
                redir @wellknown /dav/ 302
              '';
            };
            "ntfy.mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                reverse_proxy 127.0.0.1:2586 {
                  flush_interval -1
                }
              '';
            };
            "watch.mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                reverse_proxy 127.0.0.1:5000
              '';
            };
            "beszel.mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                reverse_proxy 127.0.0.1:${toString config.services.beszel.hub.port}
              '';
            };
            "rss.mcseekeri.com" = {
              extraConfig = ''
                encode zstd gzip

                reverse_proxy 127.0.0.1:${toString config.services.rsshub.settings.PORT}
              '';
            };
          }
      );
    };

    vaultwarden = {
      domain = "vault.mcseekeri.com";
      environmentFile = [ config.sops.secrets.vaultwarden_env.path ];
    };

    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
    };
    avahi.enable = false;
    niks3 = {
      httpAddr = "127.0.0.1:5751";
      cacheUrl = "https://nix.mcseekeri.com";
      priority = 51;
      s3 = {
        endpoint = "e948fb59c8aa2a756017549554f66d6a.r2.cloudflarestorage.com";
        bucket = "nix";
      };
      oidc.providers.github = {
        issuer = "https://token.actions.githubusercontent.com";
        audience = "https://niks3.mcseekeri.com";
        boundClaims = {
          repository_owner = [ "MCSeekeri" ];
          event_name = [
            "push"
            "workflow_dispatch"
          ];
        };
      };
    };

    gradient = {
      domain = "gradient.mcseekeri.com";

      environmentVariables = {
        GRADIENT_PORT = 3100;
        GRADIENT_STATE_DELETE = false;
        GRADIENT_NAR_HOT_CACHE_BYTES = 64 * 1024 * 1024;
        GRADIENT_PROTO_MAX_CONNECTIONS = 32;
        GRADIENT_DATABASE_MAX_CONNECTIONS = 8;
        GRADIENT_DATABASE_CACHE_MAX_CONNECTIONS = 8;
        GRADIENT_DATABASE_WEB_MAX_CONNECTIONS = 4;
        GRADIENT_S3_BUCKET = "gradient";
        GRADIENT_S3_REGION = "auto";
        GRADIENT_S3_ENDPOINT = "https://e948fb59c8aa2a756017549554f66d6a.r2.cloudflarestorage.com";
        GRADIENT_S3_ACCESS_KEY_ID = "85f256dde9fd8255443d55901fc83062";
      };

      state.users.admin = {
        email = "mcseekeri@outlook.com";
        password_file = config.sops.secrets.gradient_admin_password.path;
        superuser = true;
      };
    };
    postgresql.settings = {
      max_connections = 100;
      wal_compression = "zstd";
      wal_buffers = "64MB";
      checkpoint_timeout = "15min";
    };
  };

  systemd = {
    network.networks."40-warp0" = {
      routes = [
        {
          Destination = "0.0.0.0/0";
          Metric = 4242;
        }
        {
          Destination = "::/0";
          Metric = 4242;
        }
      ];
    };
    settings.Manager.DefaultLimitNOFILE = "1048576";
    services = {
      tailscaled.serviceConfig = {
        LogLevelMax = "notice";
      };

      beszel-hub = {
        serviceConfig = lib.serviceHardening {
          RestrictAddressFamilies = [
            "AF_UNIX"
            "AF_INET"
            "AF_INET6"
          ];
          ProtectHome = "read-only";
          ProtectControlGroups = lib.mkForce "strict";
          UMask = lib.mkForce "0077";
        };
      };

      ntfy-sh = {
        serviceConfig = lib.serviceHardening {
          RestrictAddressFamilies = [
            "AF_UNIX"
            "AF_INET"
            "AF_INET6"
          ];
        };
      };

      misskey = {
        after = [
          "sops-nix.service"
          "meilisearch.service"
        ];
        wants = [ "meilisearch.service" ];
        serviceConfig = {
          Restart = "on-failure";
          RestartSec = "10s";
          MemoryHigh = "1G";
          MemoryMax = "1500M";
          LoadCredential = "meili-key:${config.sops.secrets.masterKey.path}";
          ExecStartPre = lib.mkAfter [
            "${lib.getExe pkgs.replace-secret} '@MEILISEARCH_KEY@' '/run/credentials/misskey.service/meili-key' /run/misskey/default.json"
          ];
        };
      };
      "restic-backups-galzburg".serviceConfig = {
        Restart = "on-failure";
        RestartSec = "15min";
      };
      asf-claim-points = {
        description = "领取 Steam 点数商店免费物品";
        after = [ "archisteamfarm.service" ];
        wants = [ "archisteamfarm.service" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = pkgs.writeShellScript "asf-claim-points" ''
            ${pkgs.curl}/bin/curl -fsS -m 60 \
              --retry 3 --retry-connrefused --retry-delay 10 \
              -X POST \
              -H "Content-Type: application/json" \
              --data-binary '{"Command":"CPI ASF"}' \
              http://127.0.0.1:1242/Api/Command
          '';
        };
      };
    };
    timers = {
      "restic-backups-galzburg".unitConfig.X-OnlyManualStart = lib.mkForce false;
      asf-claim-points = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "*-*-* 06:00:00";
          Persistent = true;
        };
      };
    };
  };
}
