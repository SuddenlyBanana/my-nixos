{
  config,
  lib,
  pkgs,
  secrets,
  ...
}:

let
  cfg = config.hadal.bootstrap;
  asteriskEnabled = config.hadal.microvms.asterisk.enable;
  asteriskSecret = "asterisk-pjsip-auth";
  encryptedFiles = lib.filterAttrs (name: _: name != asteriskSecret || asteriskEnabled) cfg.encryptedFiles;
  guests = [
    "openbao"
    "postgresql"
    "rke2"
  ] ++ lib.optional asteriskEnabled "asterisk";
  stage = pkgs.writeShellApplication {
    name = "stage-hadal-bootstrap";
    runtimeInputs = [ pkgs.coreutils ];
    text = builtins.readFile ./scripts/stage-bootstrap.sh;
  };
  names = [
    "vm-storage-key"
    "media-storage-key"
    "ca-cert"
    "openbao-recovery-cert"
    "openbao-recovery-key"
    "openbao-role-id"
    "openbao-secret-id"
    "postgresql-role-id"
    "postgresql-secret-id"
    "rke2-token"
    "flux-ssh-key"
    "flux-known-hosts"
    "pgbackrest-pass"
    "restic-password"
    "backup-role-id"
    "backup-secret-id"
    asteriskSecret
  ];
in
{
  options.hadal.bootstrap.encryptedFiles = lib.mkOption {
    type = lib.types.attrsOf lib.types.path;
    default = secrets.hadalBootstrap or { };
    description = "Bootstrap ciphertext paths exported as hadalBootstrap by the private secrets flake.";
  };

  config = {
    warnings = lib.optional (cfg.encryptedFiles == { })
      "Hadal bootstrap ciphertexts are not configured: export secrets.hadalBootstrap in private-nixos before deployment. Evaluation alone does not prove guest bootstrap readiness.";
    assertions = [
      {
        assertion = lib.all (name: builtins.elem name names) (builtins.attrNames cfg.encryptedFiles);
        message = "Unknown hadal.bootstrap.encryptedFiles entry.";
      }
      {
        assertion = !asteriskEnabled || encryptedFiles ? ${asteriskSecret};
        message = "The Asterisk MicroVM requires hadalBootstrap.${asteriskSecret} from private-nixos.";
      }
    ];
    age.secrets = lib.mapAttrs' (
      name: file:
      lib.nameValuePair "hadal-bootstrap-${name}" {
        inherit file;
        mode = "0400";
        owner = "root";
      }
    ) encryptedFiles;

    systemd.services =
      lib.genAttrs
        (map (name: "hadal-bootstrap-${name}") guests)
        (
          unit:
          let
            name = lib.removePrefix "hadal-bootstrap-" unit;
          in
          {
            description = "Stage agenix bootstrap files for ${name}";
            after = [ "agenix-install-secrets.service" ];
            before = [
              "microvm-virtiofsd@${name}.service"
              "microvm@${name}.service"
            ];
            restartTriggers = builtins.attrValues (
              lib.filterAttrs (key: _: (name == "asterisk") == (key == asteriskSecret)) encryptedFiles
            );
            environment.BOOTSTRAP_VM = name;
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
              UMask = "0077";
              ExecStart = lib.getExe stage;
            };
          }
        )
      //
        lib.genAttrs
          (map (name: "microvm-virtiofsd@${name}") guests)
          (
            unit:
            let
              name = lib.removePrefix "microvm-virtiofsd@" unit;
            in
            {
              requires = [ "hadal-bootstrap-${name}.service" ];
              after = [ "hadal-bootstrap-${name}.service" ];
            }
          );
  };
}
