{ lib }:
lib.extend (
  final: _prev: {
    isServer = config: config.hardware.deviceType == "server";
    isLaptop = config: config.hardware.deviceType == "laptop";
    isDesktop = config: config.hardware.deviceType == "desktop";
    isAttended = config: config.hardware.deviceType != "server";

    hasIgpu = config: config.hardware.gpu.igpu != "none";
    hasDgpu = config: config.hardware.gpu.dgpu != "none";
    hasGpu = config: final.hasIgpu config || final.hasDgpu config;
    hasIntelGpu = config: config.hardware.gpu.igpu == "intel" || config.hardware.gpu.dgpu == "intel";
    hasAmdGpu = config: config.hardware.gpu.igpu == "amd" || config.hardware.gpu.dgpu == "amd";
    hasNvidiaGpu = config: config.hardware.gpu.dgpu == "nvidia";

    displayGpu =
      config:
      let
        gpu = config.hardware.gpu;
      in
      if gpu.display != "auto" then
        gpu.display
      else if gpu.igpu != "none" then
        "igpu"
      else if gpu.dgpu != "none" then
        "dgpu"
      else
        "none";

    vaapiDriver =
      config:
      let
        gpu = config.hardware.gpu;
        vendor = if final.displayGpu config == "igpu" then gpu.igpu else gpu.dgpu;
      in
      if vendor == "intel" then
        "iHD"
      else if vendor == "amd" then
        "radeonsi"
      else if vendor == "nvidia" then
        "nvidia"
      else
        null;

    hasGui =
      config:
      (config.services.xserver.enable or false)
      || (config.programs.niri.enable or false)
      || (config.programs.umbriel.enable or false)
      || (config.services.desktopManager.plasma6.enable or false);

    hasBtrfs =
      config:
      builtins.any (name: (config.fileSystems.${name}.fsType or "") == "btrfs") (
        builtins.attrNames config.fileSystems
      );

    mkWordpressPhpPools =
      { pkgs, names }:
      let
        pool = {
          user = "wordpress";
          group = "wordpress";
          phpPackage = pkgs.php.withExtensions (
            { all, ... }: with all;
            [
              bcmath
              calendar
              curl
              ctype
              dom
              exif
              fileinfo
              filter
              ftp
              gd
              gettext
              gmp
              iconv
              intl
              ldap
              mbstring
              mysqli
              mysqlnd
              openssl
              pcntl
              pdo
              pdo_mysql
              pdo_odbc
              pdo_pgsql
              pdo_sqlite
              pgsql
              posix
              readline
              session
              simplexml
              sockets
              soap
              sodium
              sysvsem
              sqlite3
              tokenizer
              xmlreader
              xmlwriter
              zip
              zlib
              redis
            ]
          );
          settings = {
            "listen.owner" = "wordpress";
            "listen.group" = "caddy";
            "listen.mode" = "0660";
            "pm" = "ondemand";
            "pm.max_children" = 4;
            "pm.process_idle_timeout" = "10s";
            "pm.max_requests" = 500;
          };
          phpOptions = {
            memory_limit = "256M";
            upload_max_filesize = "64M";
            post_max_size = "64M";
            max_execution_time = 300;
            fatal_error_backtraces = 0;
          };
        };
      in
      final.genAttrs names (_: pool);

    hardenedServiceConfig = {
      LockPersonality = true;
      NoNewPrivileges = true;
      PrivateDevices = true;
      PrivateMounts = true;
      PrivateTmp = true;
      ProcSubset = "pid";
      ProtectClock = true;
      ProtectControlGroups = true;
      ProtectHome = true;
      ProtectHostname = true;
      ProtectKernelLogs = true;
      ProtectKernelModules = true;
      ProtectKernelTunables = true;
      ProtectProc = "invisible";
      ProtectSystem = "strict";
      RemoveIPC = true;
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
      ];
      RestrictNamespaces = true;
      RestrictRealtime = true;
      RestrictSUIDSGID = true;
      SystemCallArchitectures = "native";
      SystemCallErrorNumber = "EPERM";
      SystemCallFilter = [
        "@system-service"
        "~@debug"
        "~@mount"
        "~@raw-io"
        "~@reboot"
        "~@swap"
        "~@obsolete"
        "~@cpu-emulation"
      ];
      UMask = "0077";
    };

    serviceHardening =
      extra:
      let
        readWritePaths = extra.ReadWritePaths or [ ];
        rest = removeAttrs extra [ "ReadWritePaths" ];
      in
      final.recursiveUpdate final.hardenedServiceConfig (
        { ProtectSystem = lib.mkForce "strict"; } // rest
      )
      // lib.optionalAttrs (readWritePaths != [ ]) { ReadWritePaths = final.mkAfter readWritePaths; };

    phpPoolHardening =
      writablePaths:
      removeAttrs (final.recursiveUpdate final.hardenedServiceConfig {
        ProtectSystem = lib.mkForce "strict";
        SystemCallFilter = [
          "@system-service"
          "~@debug"
          "~@mount"
          "~@raw-io"
          "~@reboot"
          "~@swap"
          "~@obsolete"
          "~@cpu-emulation"
        ];
      }) [ "UMask" ]
      // {
        ReadWritePaths = final.mkAfter writablePaths;
      };

    mkResticBackup =
      {
        repository,
        passwordFile,
        environmentFile,
        paths,
        tag,
        exclude ? [ ],
        onCalendar ? "04:00",
      }:
      {
        initialize = true;
        inherit
          repository
          passwordFile
          environmentFile
          paths
          ;
        extraBackupArgs = [
          "--tag ${tag}"
          "--compression max"
          "--skip-if-unchanged"
          "--exclude-caches"
          "--retry-lock 10m"
          "--stuck-request-timeout 10m"
        ]
        ++ lib.concatMap (pattern: [
          "--exclude"
          pattern
        ]) exclude;
        extraOptions = [
          "s3.connections=10"
          "s3.retries=5"
        ];
        pruneOpts = [
          "--keep-daily 7"
          "--keep-weekly 4"
          "--keep-monthly 6"
          "--group-by=host"
          "--retry-lock 10m"
          "--stuck-request-timeout 10m"
        ];
        checkOpts = [
          "--with-cache"
          "--read-data-subset 5%"
          "--retry-lock 10m"
          "--stuck-request-timeout 10m"
        ];
        timerConfig = {
          OnCalendar = onCalendar;
          RandomizedDelaySec = "1h";
          Persistent = true;
        };
      };
  }
)
