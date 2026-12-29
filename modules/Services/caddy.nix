{ config, lib, ... }:
let
  caddyExe = lib.getExe config.services.caddy.package;
  apparmorProfile = lib.replaceStrings [ "@CADDY_EXE@" ] [ caddyExe ] (
    builtins.readFile ./caddy.apparmor
  );
in
{
  services.caddy = {
    enable = true;
    globalConfig = lib.mkBefore ''
      grace_period 10s
    '';
  };

  systemd.services.caddy = {
    serviceConfig = lib.serviceHardening {
      ReadWritePaths = lib.optional (config.services.phpfpm.pools != { }) "/run/phpfpm";
      RestrictAddressFamilies = [
        "AF_UNIX"
        "AF_INET"
        "AF_INET6"
        "AF_NETLINK"
      ];
    };
  };

  security.apparmor = lib.mkIf config.security.apparmor.enable {
    policies.caddy = {
      state = "enforce";
      profile = apparmorProfile;
    };
  };
}
