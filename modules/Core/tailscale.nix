{
  config,
  lib,
  self,
  ...
}:
{
  services.tailscale = {
    enable = true;
    authKeyFile = config.sops.secrets."auth-key".path;
    openFirewall = true;
    useRoutingFeatures = lib.mkDefault "client";
  };

  networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];

  systemd.services.tailscaled = {
    serviceConfig.OOMScoreAdjust = -1000;
    environment.TS_DEBUG_FIREWALL_MODE = "nftables";
  };

  # 90 天一换，别忘记了……
  sops.secrets."auth-key" = {
    sopsFile = "${self}/secrets/services/tailscale.yaml";
  };
}
