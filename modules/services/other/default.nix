{self, ...}: {
  flake.nixosModules.otherServices = {
    imports = with self.nixosModules; [
      automorph
      obsidianLiveSync
      scrutiny
      synch
      teamSpeak
      telegramNotify
    ];
  };
}
