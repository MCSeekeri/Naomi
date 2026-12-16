{ pkgs, ... }: {
  programs = {
    vscodium = {
      enable = true;
      profiles.default.extensions = with pkgs.vscode-marketplace; [
        huacnlee.autocorrect
        mhutchie.git-graph
        ms-ceintl.vscode-language-pack-zh-hans
        redhat.vscode-xml
        redhat.vscode-yaml
        kermanx.p2p-live-share
      ];
    };
  };
}
