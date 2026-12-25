let
  roblor-desktop-user = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH/sr4SCrEhqqGnBOGyhD+NJqW8kKyri1/EOVGoSivTV roblor@roblor-desktop";
  roblor-desktop = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOn6aOobeUf7QSSnL9N7zDuvdUaRT++IPTbrxPZySh7V root@roblor-desktop";
  roblor-matebook = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGcR1qyCsqujW3fD87AcIbc2vg4yh+uEXhVyyZnCmaN0 root@nixos";
  nas = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBe36BHVW0IE5NZL2jTqntA/qdOMi+Hupazq3fcvF/rk root@roblor-nas";
  zimaboard = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH7KsEuec8IKirs4umLqOybI8ofMch4NoW/1M3akUuSa root@roblor-zimaboard";
  vps = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIM7ko1Hnkmv1v6B9ateXoM5KilWoZjSlocoJelZVnRJW root@localhost";
in
{
  "authelia_jwt.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "authelia_session.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "authelia_storage.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "authelia_oidc_hmac.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "authelia_oidc_key.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "lldap_jwt.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "lldap_password.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "netbird_key.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "immich_oauth.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "duckdns_key.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
    vps
  ];
  "dynu_env.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
    vps
  ];
  "seafile_oauth.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "seafile_db_admin_password.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "seafile_db_user_password.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "seafile_admin_password.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "seafile_redis_password.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "seadoc_jwt.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "brevo_password.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "ente_smtp.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "opencloud_env.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "onlyoffice_jwt.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "onlyoffice_nonce.age".publicKeys = [
    nas
    roblor-desktop-user
    zimaboard
  ];
  "vps-wg-private.age".publicKeys = [
    roblor-desktop-user
    vps
  ];
  "nas-wg-private.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "rustfs_env.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "wg-preshared.age".publicKeys = [
    roblor-desktop-user
    nas
    vps
    zimaboard
  ];
  "ups.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "gitea-runner-docker.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "gitea-runner-host.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "telegram_token.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "telegram_chat_id.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "grampsweb_oidc.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "oxicloud-env.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "dawarich-secretbase.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "authelia_oidc_dawarich.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "dreeve_env.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "authelia_oidc_dreeve.age".publicKeys = [
    roblor-desktop-user
    nas
    zimaboard
  ];
  "ai_key.age".publicKeys = [
    roblor-desktop-user
    roblor-desktop
    roblor-matebook
  ];
}
