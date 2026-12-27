{
  config,
  lib,
  ...
}:

let
  cfg = config.myNas.services.dreeve;

  host = "dreeve.${cfg.domain}";
  dataDir = toString cfg.dataDir;

  # Configurazione comune a app e daemon
  common = {
    image = cfg.image;

    environment = {
      IMPORT_MODE = "files";
      APP_URL = "https://${host}";
      TZ = if config.time.timeZone != null then config.time.timeZone else "Etc/GMT";

      # OIDC SSO via Authelia. SSO activates only when ALL four are set:
      # OIDC_ISSUER_URL, OIDC_CLIENT_ID, OIDC_CLIENT_SECRET (from the secret file),
      # OIDC_ALLOWED_USERS. See https://docs.dreeve.app/integrations/single-sign-on/
      OIDC_ISSUER_URL = "https://auth.${cfg.domain}";
      OIDC_CLIENT_ID = "dreeve";
      # Allow-list: dreeve matches a "sub" claim or a verified email. Use the email
      # (scope "email" is requested below) or the LLDAP uid if that's your sub.
      OIDC_ALLOWED_USERS = "roberto.lorenzon@hotmail.it";
    };

    # APP_SECRET, ADMIN_USERNAME, ADMIN_PASSWORD_HASH, OIDC_CLIENT_SECRET
    environmentFiles = [
      config.age.secrets.dreeve_env.path
      config.age.secrets.authelia_oidc_dreeve.path
    ];

    volumes = [
      "${dataDir}/build:/var/www/build"
      "${dataDir}/storage/database:/var/www/storage/database"
      "${dataDir}/storage/files:/var/www/storage/files"
      "${dataDir}/watch:/var/www/watch"
      "${cfg.backupDir}:/var/www/backups"
    ];
  };

  rootDir = {
    d = {
      user = "root";
      group = "root";
      mode = "0750";
    };
  };
in
{
  options.myNas.services.dreeve = {
    enable = lib.mkEnableOption "Dreeve";

    domain = lib.mkOption {
      type = lib.types.str;
      description = "Base domain for Dreeve (served on dreeve.<domain>)";
      example = "example.com";
    };

    image = lib.mkOption {
      type = lib.types.str;
      # v5.9.7
      default = "docker.io/robiningelbrecht/dreeve@sha256:24bd01dda37506b1f84a1fb2854c9d2b58886335b3ec72cd71860003675d01ff";
      description = "Container image; pinned by digest for reproducible updates";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 9002;
      description = "Local port used by Caddy to reach Dreeve";
    };

    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/mnt/hdd/dreeve";
      description = "Persistent data directory";
    };

    backupDir = lib.mkOption {
      type = lib.types.str;
      default = "${dataDir}/backups";
      defaultText = lib.literalExpression ''"''${dataDir}/backups"'';
      description = "Backup directory, preferably on another disk";
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets.dreeve_env.file = ../../secrets/dreeve_env.age;
    age.secrets.authelia_oidc_dreeve.file = ../../secrets/authelia_oidc_dreeve.age;

    virtualisation.oci-containers.containers = {
      dreeve = common // {
        ports = [ "127.0.0.1:${toString cfg.port}:8080" ];
        extraOptions = [
          "--health-cmd=curl -f http://localhost:2019/metrics"
          "--health-start-period=60s"
        ];
      };

      dreeve-daemon = common // {
        cmd = [
          "bin/console"
          "app:daemon:run"
        ];
        dependsOn = [ "dreeve" ];
        extraOptions = [
          "--health-cmd=test -f /var/www/storage/database/dreeve.db"
          "--health-start-period=5s"
        ];
      };
    };

    systemd.tmpfiles.settings."10-dreeve" = {
      "${dataDir}" = rootDir;
      "${dataDir}/build" = rootDir;
      "${dataDir}/storage" = rootDir;
      "${dataDir}/storage/database" = rootDir;
      "${dataDir}/storage/files" = rootDir;
      "${dataDir}/watch" = rootDir;
      "${cfg.backupDir}" = rootDir;
    };

    services.caddy.virtualHosts."*.${cfg.domain}".extraConfig = ''
      @dreeve host ${host}

      handle @dreeve {
        reverse_proxy 127.0.0.1:${toString cfg.port}
      }
    '';
  };
}
