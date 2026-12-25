{
  config, # unstable,
  inputs,
  pkgs,
  variants,
  ...
}:

{
  imports = [
    ./programs/alacritty.nix
    ./programs/bash.nix
    ./programs/git.nix
    ./programs/helix.nix
    ./programs/fish.nix
    ./programs/rustic.nix
    ./programs/vscode.nix
    ./programs/zathura.nix
    ./programs/wezterm.nix
    ./programs/ai.nix
  ]
  ++ (
    if (variants.hyprland) then
      [
        # ./programs/anyrun.nix
        ./programs/fuzzel.nix
        ./programs/hyprland/hyprland.nix
        ./programs/mako.nix
        ./programs/eww/eww.nix
        # ./programs/hyprpanel.nix
      ]
    else
      [ ]
  )
  ++ (
    if (variants.hostName == "roblor-desktop") then
      [
        ./programs/mangohud.nix
      ]
    else
      [ ]
  );

  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.username = "roblor";
  home.homeDirectory = "/home/roblor";

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = variants.initialVersion;

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.nix-index = {
    enable = true;
    enableFishIntegration = true;
  };

  home.packages =
    with pkgs;
    [
      firefox
      google-chrome
      cryptsetup
      gcc
      telegram-desktop
      # nodejs
      tree-sitter
      ripgrep
      fd
      bibata-cursors
      spotify
      # zoom-us
      lm_sensors
      starship
      onlyoffice-desktopeditors
      ddcutil
      rustic
      libva-utils
      profile-sync-daemon
      zoxide
      nix-your-shell
      clang-tools
      rust-analyzer
      nil
      taplo
      cachix
      bash-language-server
      cargo-generate
      quickemu
      tor-browser
      # unstable.cliphist
      # unstable.wluma
      jq
      socat
      # inputs.hyprland-contrib.packages.${pkgs.system}.grimblast
      # kicad
      nemo
      # hyprutils
      ethtool
      darktable
      mattermost-desktop
      rquickshare
      vlc
      tinymist
      probe-rs-tools
      deploy-rs
      zed-editor-fhs
      tea
    ]
    ++ (
      if (variants.hyprland) then
        [
          grimblast
          wl-clipboard
          cliphist
          wluma
          mako
          hypridle
          hyprlock
          hyprpaper
          wlsunset
          brightnessctl
          eww
          waypipe
        ]
      else
        [ ]
    )
    ++ (
      if (variants.hostName == "roblor-desktop") then
        let
          strata-cli = pkgs.buildFHSEnv {
            name = "strata-cli";
            targetPkgs =
              p: with p; [
                curl
                cacert
                gnutar
                gzip
                coreutils
                gawk
                gnused
                pciutils
                stdenv.cc.cc.lib
                zlib
                libffi
                openssl
                sqlite
                ncurses
                xz
                # Se lanci anche il motore GPU da CLI, aggiungi qui le tue librerie (es. vulkan-loader mesa)
              ];
            runScript = "/home/roblor/.local/share/strata/terminal/current/bin/strata";
          };
        in
        [
          openrgb-with-all-plugins
          lact
          lsp-ai
          shotcut
          inkscape
          kicad
          rapidraw
          (appimageTools.wrapType2 {
            pname = "atomic-chat";
            version = "2.6.15";
            src = fetchurl {
              url = "https://github.com/AtomicBot-ai/Atomic-Chat/releases/download/v2.6.15/Atomic.Chat_2.6.15_amd64.AppImage";
              sha256 = "15pp3bscjjb7fgnyvr56kzf5p8hjymy55v34cbx0016kng593kp4";
            };
            extraPkgs =
              pkgs: with pkgs; [
                libgpg-error
                libgcrypt
              ];
          })
          (appimageTools.wrapType2 {
            pname = "strata";
            version = "0.2.41";
            src = fetchurl {
              url = "https://github.com/Niko1221/Strata/releases/download/v0.2.41/Strata-0.2.41-linux-x86_64.AppImage";
              sha256 = "1xdj1bsck0jl6ifqjl02cddxbs8dfn6zhs5bg6apxafibp3gpn43";
            };
            profile = ''
              unset GIO_EXTRA_MODULES
            '';
            # extraPkgs = pkgs: with pkgs; [
            # ];
          })
          strata-cli
        ]
      else
        [
          moonlight-qt
        ]
    );

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    # x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Amber";
    size = 24;
  };

  gtk = {
    enable = true;
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Amber";
      size = 24;
    };
  };

  programs.quickshell.enable = true;

  # gtk = {
  #   enable = true;
  #   theme = {
  #     package = pkgs.flat-remix-gtk;
  #     name = "Flat-Remix-GTK-Grey-Darkest";
  #   };

  #   iconTheme = {
  #     package = pkgs.gnome.adwaita-icon-theme;
  #     name = "Adwaita";
  #   };

  #   font = {
  #     name = "Sans";
  #     size = 11;
  #   };
  # };

  services.mpris-proxy.enable = true;
}
