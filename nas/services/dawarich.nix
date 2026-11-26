{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.myNas.services.dawarich;
  dawarichHost = "dawarich.${cfg.domain}";
in
{
  options.myNas.services.dawarich = {
    enable = lib.mkEnableOption "Abilita Dawarich";
    domain = lib.mkOption {
      type = lib.types.str;
      description = "Dominio base per i servizi del NAS";
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets.dawarich-secretfiles = {
      file = ../../secrets/dawarich-secretbase.age;
      owner = config.services.dawarich.user;
      group = config.services.dawarich.group;
    };

    age.secrets.dawarich-brevo = {
      file = ../../secrets/brevo_password.age;
      owner = config.services.dawarich.user;
      group = config.services.dawarich.group;
    };

    # Corretto sotto age.secrets
    age.secrets.authelia_dawarich_password = {
      file = ../../secrets/authelia_oidc_dawarich.age;
      owner = config.services.dawarich.user;
      group = config.services.dawarich.group;
    };

    services.dawarich = {
      enable = true;
      webPort = 3212;
      smtp = {
        host = "smtp-relay.brevo.com";
        port = 587;
        user = "9ecdc8001@smtp-brevo.com";
        fromAddress = "Dawarich <roberto.lorenzon.2001@gmail.com>";
        passwordFile = config.age.secrets.dawarich-brevo.path;
      };
      localDomain = dawarichHost;
      environment = {
        RAILS_ENV = "production";
        SELF_HOSTED = "true";
        TIME_ZONE = "Europe/Rome";

        APPLICATION_HOSTS = "${dawarichHost},${cfg.domain},localhost,127.0.0.1";
        APPLICATION_PROTOCOL = "https";
        STORE_GEODATA = "true";

        OIDC_CLIENT_ID = "dawarich";
        # OIDC_CLIENT_SECRET viene caricato in modo sicuro da extraEnvFiles qui sotto
        OIDC_ISSUER = "https://auth.${cfg.domain}";
        OIDC_REDIRECT_URI = "https://dawarich.${cfg.domain}/users/auth/openid_connect/callback";
        OIDC_PROVIDER_NAME = "Sign in with Authelia";
        OIDC_AUTO_REGISTER = "true";
        ALLOW_EMAIL_PASSWORD_REGISTRATION = "false";
        ALLOW_EMAIL_PASSWORD_LOGIN = "false";
      };

      # Carica OIDC_CLIENT_SECRET=<valore_in_chiaro> dal file decifrato da agenix
      extraEnvFiles = [
        config.age.secrets.authelia_dawarich_password.path
      ];

      configureNginx = false;
      secretKeyBaseFile = config.age.secrets.dawarich-secretfiles.path;
    };

    services.caddy.virtualHosts."*.${cfg.domain}".extraConfig = ''
      @dawarich host ${dawarichHost}

      handle @dawarich {
        reverse_proxy 127.0.0.1:3212
      }
    '';
  };
}
