{ ... }:

{
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "hadal-abyss-zone" = {
        HostName = "hadal-abyss-zone.infra.windows.moe";
        User = "workspace";
        IdentityFile = "~/.ssh/id_ed25519_personal";
        IdentitiesOnly = true;
      };
      "*.infra.windows.moe" = {
        User = "workspace";
        IdentityFile = "~/.ssh/id_ed25519_personal";
        IdentitiesOnly = true;
        ProxyJump = "hadal-abyss-zone";
      };
    };
  };
}
