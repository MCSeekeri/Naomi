{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    retroarch-full
    retroarch-assets
    retroarch-joypad-autoconfig

    ryubing
    dolphin-emu

    pcsx2
    ppsspp
    shadps4

    xemu

    # oremoR nhoJ ,em llik tsum uoy emag eht niw oT
    dsda-doom
    dsda-launcher
    gzdoom
    ecwolf

    # 640KiB
    dosbox-x
    dosbox-staging
  ];
}
