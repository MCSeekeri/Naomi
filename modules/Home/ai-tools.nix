{ pkgs, inputs, ... }: {
  home.packages = with inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}; [
    codex
    omp
    zcode
    chatgpt
    antigravity-cli
    tokscale
    pkgs.nur.repos.MCSeekeri.computer-use-linux
    (pkgs.nur.repos.MCSeekeri.tern.override {
      withPipeWire = true;
      withWebEngine = true;
    })
  ];
}
