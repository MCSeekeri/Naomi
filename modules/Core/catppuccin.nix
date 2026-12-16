{ inputs, ... }:
let
  palette = {
    enable = true;
    autoEnable = true;
    flavor = "mocha";
    accent = "lavender";
  };
in
{
  imports = [ inputs.catppuccin.nixosModules.catppuccin ];

  catppuccin = palette // {
    cache.enable = true;
    fish.enable = false;
  };

  home-manager.sharedModules = [
    inputs.catppuccin.homeModules.catppuccin
    {
      catppuccin = palette // {
        gtk.icon.enable = false;
        librewolf.enable = false;
        qt5ct.enable = true;
        starship.enable = false;
        thunderbird.enable = false;
      };
    }
  ];
}
