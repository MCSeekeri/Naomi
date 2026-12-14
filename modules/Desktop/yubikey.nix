{ pkgs, ... }: {
  hardware.gpgSmartcards.enable = true;

  programs = {
    yubikey-manager.enable = true;
    yubikey-touch-detector.enable = true;
  };

  environment.systemPackages = [ pkgs.yubioath-flutter ];

  security.pam = {
    u2f.settings = {
      cue = true;
      cue_prompt = "请触摸 YubiKey 完成验证";
    };
    services.login.u2f.enable = true;
  };
}
