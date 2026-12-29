{
  config,
  lib,
  pkgs,
  ...
}:
let
  cowrieVolumePath = "/var/lib/containers/storage/volumes/cowrie-var/_data";
in
{
  # 这玩意的目录结构乱的一批，用标准打包甚至能整出来 /var/lib/cowrie/var/lib/cowrie/downloads 这种令人反胃的地址
  # 摆了，直接上容器

  virtualisation.oci-containers.containers.cowrie = {
    image = "docker.io/cowrie/cowrie:latest";
    labels."io.containers.autoupdate" = "registry";
    podman.sdnotify = "healthy";
    ports = [
      "22:22/tcp"
      "23:23/tcp"
    ];
    volumes = [
      "cowrie-etc:/cowrie/cowrie-git/etc"
      "cowrie-var:/cowrie/cowrie-git/var"
      "cowrie-fs:/cowrie/cowrie-git/honeyfs"
    ];
    environment = {
      COWRIE_HONEYPOT_LOGTYPE = "plain";
      COWRIE_STDOUT = "yes";
      COWRIE_HONEYPOT_HOSTNAME = config.networking.hostName;
      COWRIE_HONEYPOT_SENSOR_NAME = "${config.networking.hostName}-cowrie";
      COWRIE_HONEYPOT_DOWNLOAD_LIMIT_SIZE = "52428800";
      COWRIE_HONEYPOT_TTYLOG_MIN_FREE = "2147483648";
      COWRIE_SHELL_KERNEL_VERSION = "2.6.32-754.35.1.el6.x86_64";
      COWRIE_SHELL_KERNEL_BUILD_STRING = "#1 SMP Sat Nov 7 12:42:14 UTC 2020";
      COWRIE_SHELL_SSH_VERSION = "OpenSSH_5.3p1, OpenSSL 1.0.1e-fips 11 Feb 2013"; # 用 ssh-audit 能看出来问题，没法精确模拟陈年 CentOS
      COWRIE_SSH_LISTEN_ENDPOINTS = "tcp:22:interface=0.0.0.0";
      COWRIE_SSH_VERSION = "SSH-2.0-OpenSSH_5.3";
      COWRIE_SSH_AUTH_KEYBOARD_INTERACTIVE_ENABLED = "yes";
      COWRIE_SSH_PUBLIC_KEY_AUTH = "ssh-rsa,ecdsa-sha2-nistp256";
      COWRIE_SSH_CIPHERS = "aes128-ctr,aes192-ctr,aes256-ctr,arcfour256,arcfour128,aes128-cbc,3des-cbc";
      COWRIE_SSH_MACS = "hmac-sha1,hmac-md5,hmac-sha1-96";
      COWRIE_TELNET_ENABLED = "yes";
      COWRIE_TELNET_LISTEN_ENDPOINTS = "tcp:23:interface=0.0.0.0";
    };
    extraOptions = [
      "--cap-add=NET_BIND_SERVICE"
      "--health-cmd=${
        builtins.toJSON [
          "CMD"
          "python3"
          "-c"
          "import socket; s = socket.create_connection(('127.0.0.1', 22), timeout=3); assert s.recv(255).startswith(b'SSH-'); s.close()"
        ]
      }"
      "--health-timeout=5s"
      "--health-start-period=60s"
      "--health-on-failure=kill"
    ];
  };

  systemd.services.podman-cowrie = {
    after = [ "sops-nix.service" ];
    wants = [ "sops-nix.service" ];
    serviceConfig.TimeoutStartSec = lib.mkForce "5min";
  };

  services.logrotate.settings.cowrie = {
    files = [ "${cowrieVolumePath}/log/cowrie/cowrie.json" ];
    frequency = "daily";
    rotate = 180;
    dateext = true;
    compress = true;
    compresscmd = "${pkgs.zstd}/bin/zstd";
    uncompresscmd = "${pkgs.zstd}/bin/unzstd";
    compressext = ".zst";
    compressoptions = "--rm -T0 -6";
    copytruncate = true;
    su = "root root";
  };

  systemd.services.cowrie-prune = {
    description = "Prune old Cowrie logs and downloaded samples";
    path = [
      pkgs.findutils
      pkgs.podman
    ];
    serviceConfig = {
      Type = "oneshot";
      Nice = 19;
      IOSchedulingClass = "best-effort";
      IOSchedulingPriority = 7;
    };
    script = ''
      vol="$(podman volume inspect cowrie-var --format '{{.Mountpoint}}' 2>/dev/null)" || exit 0
      find "$vol/log/cowrie" -type f ! -name 'cowrie.json' -mtime +180 -delete
      find "$vol/lib/cowrie/tty" -type f -mtime +180 -delete
      find "$vol/lib/cowrie/downloads" -type f -mtime +30 -delete
    '';
  };

  systemd.timers.cowrie-prune = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "03:30";
      Persistent = true;
    };
  };
}
