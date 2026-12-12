{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    (retroarch.withCores (
      cores: with cores; [
        # 京都水泥厂
        mesen
        bsnes
        mupen64plus
        sameboy
        mgba
        melondsds
        citra
        dolphin
        # 所有的游戏在这里集结
        swanstation
        pcsx2
        ppsspp
        # 汤川专务
        genesis-plus-gx
        beetle-saturn
        flycast
        # 凶
        bluemsx

        beetle-pce
        fbneo
        stella
      ]
    ))

    ryubing
    dolphin-emu

    nur.repos.MCSeekeri.pcsx2-parallel-gs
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
