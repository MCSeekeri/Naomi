{
  config,
  lib,
  pkgs,
  ...
}:
{
  environment.systemPackages = [ pkgs.sbctl ];
  services.bootvine.enable = lib.mkIf (lib.isAttended config) (lib.mkDefault true);
  boot = {
    # efi.canTouchEfiVariables = false;
    # 在部分 EFI 分区不可修改的设备上需要这个选项
    # efi.efiSysMountPoint = "/boot/EFI";
    loader.limine = {
      enable = lib.mkDefault true;
      # 启动的时候最多显示 20 个版本
      # 如果跑了 20 个配置文件还没修好 Bug，我建议你反思下
      maxGenerations = lib.mkDefault 20;
    };
    tmp = {
      cleanOnBoot = lib.mkDefault true;
      useZram = lib.mkDefault true;
    };
    kernel.sysctl = {
      "kernel.sysrq" = 1;
      # PrtSc 或者 Fn+S
      # Alt+SysRq+f 触发 OOM Killer
      # 如果还救不回来，那就 Reboot Even If System Utterly Broken
      "vm.max_map_count" = 2147483642;
      "vm.dirty_bytes" = lib.mkDefault 536870912;
      "vm.dirty_background_bytes" = lib.mkDefault 67108864;
      "kernel.panic" = 15; # 内核恐慌 15 秒之后重启
    };
  };
}
