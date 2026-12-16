_: {
  programs.ghostty = {
    enable = true;
    settings = {
      font-size = 16;
      font-family = [
        "Maple Mono Normal NF CN"
        "Noto Color Emoji"
      ];
      background-opacity = 0.85;
      shell-integration-features = "cursor,sudo,title,ssh-env,ssh-terminfo,path";

      linux-cgroup = "single-instance";
      linux-cgroup-memory-limit = 2 * 1024 * 1024 * 1024;
    };
  };
}
