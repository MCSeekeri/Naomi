{
  config,
  lib,
  pkgs,
  self,
  modulesPath,
  ...
}:
let
  siyuanPort = 6806;
in
{
  imports = [
    ./disko-config.nix
    (modulesPath + "/profiles/qemu-guest.nix")

    "${self}/modules/Core"
    "${self}/modules/Core/prc.nix"

    "${self}/modules/Services/cloudflared.nix"
    "${self}/modules/Services/caddy.nix"
    "${self}/modules/Services/geph5.nix"
    "${self}/modules/Services/mysql.nix"
    "${self}/modules/Services/postgresql.nix"
    "${self}/users/remote"
  ];

  networking = {
    hostName = "chelyabinsk";
  };
  boot = {
    tmp.useZram = false;
  };

  zramSwap = {
    memoryPercent = lib.mkForce 50;
    priority = lib.mkForce 10;
  };

  hardware = {
    cpu.type = "qemu";
    deviceType = "server";
    enableAllFirmware = false;
  };

  system.stateVersion = "26.11";
  documentation.enable = false;
  sops.secrets = {
    "forgejo-turnstile-sitekey" = {
      sopsFile = "${self}/secrets/hosts/chelyabinsk/forgejo.yaml";
    };
    "forgejo-turnstile-secret" = {
      sopsFile = "${self}/secrets/hosts/chelyabinsk/forgejo.yaml";
    };
    "forgejo-r2-access-key" = {
      sopsFile = "${self}/secrets/hosts/chelyabinsk/forgejo.yaml";
    };
    "forgejo-r2-secret" = {
      sopsFile = "${self}/secrets/hosts/chelyabinsk/forgejo.yaml";
    };
    "siyuan-env" = {
      sopsFile = "${self}/secrets/hosts/chelyabinsk/siyuan.env";
      format = "dotenv";
      key = "";
    };
    restic_password = {
      sopsFile = "${self}/secrets/hosts/chelyabinsk/restic.yaml";
      key = "RESTIC_PASSWORD";
    };
    restic_r2_env = {
      sopsFile = "${self}/secrets/hosts/chelyabinsk/restic.env";
      format = "dotenv";
      key = "";
    };
  };

  users = {
    users = {
      remote.openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPLrxsKjyzH3Ar+W0KqbpnJvMRtdF4PdPsNSiP9kv12m 2601677867@qq.com"
      ];

      deploy = {
        isNormalUser = true;
        home = "/var/www/remember11.com";
        group = "caddy";
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB7CFTArcv1HbYM+RI24Xh6ZlC7v2vZr+6EQC6cas6lm Github_Action"
        ];
        shell = pkgs.bash;
      };

      wordpress = {
        isSystemUser = true;
        uid = 33;
        group = "wordpress";
      };
    };

    groups.wordpress.gid = 988;
  };

  services = {
    forgejo = {
      enable = true;

      lfs.enable = true;

      database.type = "postgres";

      secrets = {
        service = {
          CF_TURNSTILE_SITEKEY = config.sops.secrets."forgejo-turnstile-sitekey".path;
          CF_TURNSTILE_SECRET = config.sops.secrets."forgejo-turnstile-secret".path;
        };
        lfs = {
          MINIO_ACCESS_KEY_ID = config.sops.secrets."forgejo-r2-access-key".path;
          MINIO_SECRET_ACCESS_KEY = config.sops.secrets."forgejo-r2-secret".path;
        };
      };

      settings = {
        server = {
          DOMAIN = "git.remember11.com";
          ROOT_URL = "https://git.remember11.com/";

          HTTP_ADDR = "127.0.0.1";
          HTTP_PORT = 3000;
          SSH_PORT = 22;
          SSH_DOMAIN = "git.remember11.com";

          OFFLINE_MODE = false;
        };

        repository = {
          DEFAULT_PRIVATE = "private";
        };

        "repository.upload" = {
          FILE_MAX_SIZE = 512;
          MAX_FILES = 20;
        };
        attachment = {
          MAX_SIZE = 2048;
          ALLOWED_TYPES = "*/*";
        };

        lfs = {
          LFS_HTTP_AUTH_EXPIRY = "24h";

          STORAGE_TYPE = "minio";
          MINIO_ENDPOINT = "e948fb59c8aa2a756017549554f66d6a.r2.cloudflarestorage.com";
          MINIO_BUCKET = "forgejo";
          MINIO_LOCATION = "auto";
          MINIO_USE_SSL = true;
          MINIO_CHECKSUM_ALGORITHM = "md5";
          SERVE_DIRECT = true;
        };

        mailer = {
          ENABLED = true;
          PROTOCOL = "sendmail";
          FROM = "forgejo@exampletext.team";
        };

        service = {
          DISABLE_REGISTRATION = true;

          ENABLE_CAPTCHA = true;
          CAPTCHA_TYPE = "cfturnstile";
          REQUIRE_CAPTCHA_FOR_LOGIN = true;
          REQUIRE_EXTERNAL_REGISTRATION_CAPTCHA = true;

          DEFAULT_KEEP_EMAIL_PRIVATE = true;
        };
        cron = {
          ENABLED = true;
          RUN_AT_START = true;
        };
        "cron.git_gc_repos" = {
          ENABLED = true;
          RUN_AT_START = false;
          SCHEDULE = "@every 168h";
        };
      };
    };
    caddy = {
      openFirewall = true;
      virtualHosts = {
        "remember11.com" = {
          extraConfig = ''
            root * /var/www/remember11.com
            encode zstd gzip
            file_server
          '';
        };
        "git.remember11.com" = {
          extraConfig = ''
            encode zstd gzip
            reverse_proxy 127.0.0.1:3000 {
              flush_interval -1
            }
          '';
        };
        "pj31wiki.remember11.com" = {
          extraConfig = ''
            encode zstd gzip
            reverse_proxy 127.0.0.1:${toString siyuanPort}
          '';
        };
        "fantrans.remember11.com" = {
          extraConfig = ''
            root * /var/www/wordpress/transteam
            encode zstd gzip
            php_fastcgi unix//run/phpfpm/transteam.sock
            file_server
          '';
        };
        ":8080" = {
          extraConfig = ''
            bind 127.0.0.1
            root * /var/www/wordpress/studio
            encode zstd gzip
            php_fastcgi unix//run/phpfpm/studio.sock {
                env HTTPS on
            }
            file_server
          '';
        };
      };
    };

    mysql = {
      ensureDatabases = [
        "transteam"
        "studio"
      ];
      ensureUsers = [
        {
          name = "wordpress";
          ensurePermissions = {
            "transteam.*" = "ALL PRIVILEGES";
            "studio.*" = "ALL PRIVILEGES";
          };
        }
      ];
      settings = {
        mysqld.skip-networking = true;
      };
    };
    postgresql.settings = {
      shared_buffers = "128MB";
      effective_cache_size = "512MB";
      maintenance_work_mem = "64MB";
    };
    journald.settings.Journal = {
      SystemMaxUse = "200M";
      MaxRetentionSec = "1week";
    };

    redis.servers.wordpress = {
      enable = true;
      bind = null;
      port = 0;
      group = "wordpress";
      unixSocket = "/run/redis-wordpress/redis.sock";
      save = [ ];
      settings = {
        maxmemory = "128mb";
        "maxmemory-policy" = "allkeys-lru";
      };
    };

    restic.backups.chelyabinsk = lib.mkResticBackup {
      repository = "s3:https://e948fb59c8aa2a756017549554f66d6a.r2.cloudflarestorage.com/chelyabinsk";
      passwordFile = config.sops.secrets.restic_password.path;
      environmentFile = config.sops.secrets.restic_r2_env.path;
      paths = [
        "/var/backup"
        "/var/www/wordpress"
        "/var/lib/siyuan"
        "/var/lib/forgejo"
      ];
      tag = "chelyabinsk";
    };

    phpfpm.pools = lib.mkWordpressPhpPools {
      inherit pkgs;
      names = [
        "transteam"
        "studio"
      ];
    };

    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
    };
  };

  virtualisation.oci-containers.containers = {
    siyuan = {
      image = "docker.io/b3log/siyuan:latest";
      labels."io.containers.autoupdate" = "registry";
      podman.sdnotify = "healthy";
      autoStart = true;
      ports = [ "127.0.0.1:${toString siyuanPort}:6806" ];
      environment.TZ = "Asia/Shanghai";
      environmentFiles = [ config.sops.secrets."siyuan-env".path ];
      volumes = [ "/var/lib/siyuan:/siyuan/workspace:Z" ];
      cmd = [
        "--workspace=/siyuan/workspace/"
        "serve"
      ];
      extraOptions = [
        "--health-cmd=wget -qO- --post-data='{}' http://127.0.0.1:6806/api/system/bootProgress | grep -Eq '\"progress\"[[:space:]]*:[[:space:]]*100([,}[:space:]])'"
        "--health-timeout=5s"
        "--health-start-period=60s"
        "--health-on-failure=kill"
      ];
    };
  };

  systemd = {
    tmpfiles.rules = [
      "d /var/www/remember11.com 0750 deploy caddy -"
      "d /var/www/wordpress 0755 root root -"
      "d /var/www/wordpress/transteam 0755 wordpress wordpress -"
      "d /var/www/wordpress/studio 0755 wordpress wordpress -"
      "d /var/lib/siyuan 0755 root root -"
    ];

    services = {
      "cloudflared-tunnel-chelyabinsk".environment.TUNNEL_TRANSPORT_PROTOCOL = lib.mkForce "http2";
      podman-siyuan.serviceConfig.TimeoutStartSec = lib.mkForce "5min";
      "redis-wordpress".serviceConfig = {
        ProcSubset = "pid";
        ProtectProc = "invisible";
        RemoveIPC = true;
      };
    }
    // lib.genAttrs [ "phpfpm-transteam" "phpfpm-studio" ] (name: {
      serviceConfig = lib.phpPoolHardening (
        [ "/var/www/wordpress/${lib.removePrefix "phpfpm-" name}" ]
        ++ lib.optional config.services.mysql.enable "/run/mysqld"
        ++ lib.optional config.services.redis.servers.wordpress.enable "/run/redis-wordpress"
      );
    });
  };
}
