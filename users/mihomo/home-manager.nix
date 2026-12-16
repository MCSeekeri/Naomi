{ pkgs, self, ... }: {
  imports = [
    "${self}/modules/Home/browser/chromium.nix"
    "${self}/modules/Home/vscode.nix"
    "${self}/modules/Home/prc.nix"
  ];
  home = {
    username = "mihomo";
    homeDirectory = "/home/mihomo";
    stateVersion = "26.11";
    packages = with pkgs; [ motrix ];
  };

  programs = {
    fish.enable = true;
    plasma = {
      enable = true;
      workspace = {
        colorScheme = "BreezeDark";
        wallpaper = "${pkgs.hyprland}/share/hypr/wall2.png";
      };
      configFile = {
        "klipperrc"."General"."IgnoreImages" = false; # 剪切板，伟大，无需多言
        "klipperrc"."General"."MaxClipItems" = 150;
        "kwinrc"."Wayland"."InputMethod" = {
          value = "/run/current-system/sw/share/applications/fcitx5-wayland-launcher.desktop";
          shellExpand = true;
        };
        "kwinrc"."Wayland"."VirtualKeyboardEnabled" = true;
        "kwinrc"."Xwayland"."Scale" = 1.25;
      };
    };
  };
}
