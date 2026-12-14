{ pkgs, inputs, ... }: {
  home.packages = with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
    codex
    omp
    orca
    zcode
    chatgpt
    antigravity-cli
    tokscale
    pkgs.nur.repos.MCSeekeri.computer-use-linux
  ];
}
