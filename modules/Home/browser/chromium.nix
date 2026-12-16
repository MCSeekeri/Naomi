{
  programs = {
    chromium = {
      enable = true;
      commandLineArgs = [
        "--disable-breakpad"
        "--disable-domain-reliability"
        "--no-pings"
        "--no-service-autorun"
      ];
      extensions = [
        { id = "cjpalhdlnbpafiamejdnhcphjbkeiagm"; } # ublock origin
        { id = "bdiifdefkgmcblbcghdlonllpjhhjgof"; } # 简约翻译
      ];
    };
  };
}
