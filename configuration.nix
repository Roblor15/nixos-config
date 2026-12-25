{
  config,
  pkgs,
  lib,
  inputs,
  variants,
  ...
}:

{
  imports =
    if (variants.hostName == "roblor-matebook") then
      [
        ./hardware-configuration-matebook.nix
      ]
    else if (variants.hostName == "roblor-desktop") then
      [
        ./hardware-configuration-desktop.nix
      ]
    else
      [ ];

  nixpkgs.config.permittedInsecurePackages = [
    "libsoup-2.74.3"
  ];

  # programs.corectrl.enable = true;
  services.lact.enable = (variants.hostName == "roblor-desktop");
  boot.kernelParams =
    if (variants.hostName == "roblor-desktop") then
      [
        "amdgpu.ppfeaturemask=0xffffffff"
      ]
    else if (variants.hostName == "roblor-matebook") then
      [
        "nvme_core.default_ps_max_latency_us=5500"
      ]
    else
      [ ];
  boot.kernelPackages =
    if (variants.hostName == "roblor-desktop") then pkgs.linuxPackages_latest else pkgs.linuxPackages;

  nix.settings = {
    builders-use-substitutes = true;
    substituters = [
      "https://hyprland.cachix.org"
      "https://anyrun.cachix.org"
      "https://nix-community.cachix.org"
    ];
    trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "anyrun.cachix.org-1:pqBobmOjI7nKlsUMV25u9QHa9btJK65/C8vnO3p346s="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
    trusted-users = [
      "root"
      "roblor"
    ];
  };

  boot.supportedFilesystems = [ "ntfs" ];

  hardware.i2c.enable = true;

  # Bootloader.
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/etc/secureboot";
  };

  # Enable swap on luks
  boot.initrd.luks.devices =
    if (variants.hostName == "roblor-desktop") then
      {
        "luks-3120b0d0-a11c-4b71-acc1-5786217863d2".device =
          "/dev/disk/by-uuid/3120b0d0-a11c-4b71-acc1-5786217863d2";
      }
    else
      { };

  networking.hostName = variants.hostName; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Rome";
  # time.timeZone = "Europe/Helsinki";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "it_IT.UTF-8";
    LC_IDENTIFICATION = "it_IT.UTF-8";
    LC_MEASUREMENT = "it_IT.UTF-8";
    LC_MONETARY = "it_IT.UTF-8";
    LC_NAME = "it_IT.UTF-8";
    LC_NUMERIC = "it_IT.UTF-8";
    LC_PAPER = "it_IT.UTF-8";
    LC_TELEPHONE = "it_IT.UTF-8";
    LC_TIME = "it_IT.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;
  services.xserver.videoDrivers = lib.mkIf (variants.hostName == "roblor-desktop") [ "amdgpu" ];

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = (variants.hostName == "roblor-matebook");
  services.displayManager.sddm = {
    enable = (variants.hostName == "roblor-desktop");
    theme = "catppuccin-latte-yellow";
  };

  # Enable Autologin
  services.displayManager.autoLogin = {
    enable = (variants.hostName == "roblor-desktop");
    user = "roblor";
  };

  # Tell the display manager to boot straight into Hyprland
  services.displayManager.defaultSession = "hyprland";

  services.desktopManager.gnome.enable = variants.gnome;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = if (variants.hostName == "roblor-matebook") then "it" else "us";
    variant = "";
  };

  # Configure console keymap
  console.keyMap = lib.mkIf (variants.hostName == "roblor-matebook") "it2";

  # Enable CUPS to print documents.
  services.printing = {
    enable = true;
    drivers = with pkgs; [
      hplip
    ];
  };

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true; # Open port 5353 for mDNS discovery
    settings.publish = {
      disable-publishing = false; # ex: publish.enable = true
      disable-user-service-publishing = false; # ex: publish.userServices = true
      publish-addresses = true; # implied by the old userServices = true
    };
  };

  # Enable sound with pipewire.
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  users.groups.plugdev = { };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.roblor = {
    isNormalUser = true;
    description = "Roberto";
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
      "dialout"
      "video"
      "i2c"
      "adbusers"
      "plugdev"
      "vboxusers"
      "tss"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMZQFd6dJ1F8f8lHnJ0OEGnnR7LODjshdu3wz/S/okSW roblor@nixos"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH/sr4SCrEhqqGnBOGyhD+NJqW8kKyri1/EOVGoSivTV roblor@roblor-desktop"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHs8fZIPGNqw3rtvzw80UkN/uan20sNzXh1AHuy/UcAm General purpose key"
      "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBGIlkz6tQ5lwvgcYogFpHQm84fbO1btLaFp5EBZbn0slL+bC1zEvfVZEV9JePUI/254FnaUl6qUULI0Ad/fNFqU="
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  networking.firewall.enable = true;
  # API di Strata sul desktop, usata da opencode anche dagli altri portatili
  networking.firewall.allowedTCPPorts = lib.optionals (variants.hostName == "roblor-desktop") [ 47831 ];
  networking.interfaces = lib.mkIf (variants.hostName == "roblor-desktop") {
    enp14s0.wakeOnLan = {
      enable = true;
      policy = [ "magic" ];
    };
  };

  # systemd.services.enable-wol = {
  #   description = "Force-enable Wake-on-LAN";
  #   wantedBy = [ "multi-user.target" ];
  #   serviceConfig = {
  #     ExecStart = "${pkgs.ethtool}/sbin/ethtool -s enp14s0 wol g";
  #   };
  # };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = variants.initialVersion; # Did you read the comment?

  fonts.packages = with pkgs; [
    cascadia-code
    jetbrains-mono
    ibm-plex
    (iosevka-bin.override { variant = "SGr-IosevkaTerm"; })
    (iosevka-bin.override { variant = "Aile"; })
    # (iosevka.override {
    #   set = "Term";
    #   privateBuildPlan = ''
    #     [buildPlans.IosevkaTermCustom]
    #     family = "Iosevka Term Custom"
    #     spacing = "term"
    #     serifs = "sans"
    #     noCvSs = true
    #     exportGlyphNames = false

    #     [buildPlans.IosevkaTermCustom.widths.Normal]
    #     shape = 500
    #     menu = 5
    #     css = "normal"

    #     [buildPlans.IosevkaTermCustom.widths.Extended]
    #     shape = 600
    #     menu = 7
    #     css = "expanded"
    #     [buildPlans.IosevkaTermCustom.widths.UltraExtended]
    #     shape = 720
    #     menu = 9
    #     css = "ultra-expanded"
    #   '';
    # })
  ];

  environment.systemPackages = (
    with pkgs;
    [
      gparted
      (pkgs.catppuccin-sddm.override {
        flavor = "latte";
        accent = "yellow";
        font = "Iosevka Aile";
        fontSize = "16";
        # background = "${./wallpaper.png}";
        loginBackground = true;
      })
    ]
  );

  environment.gnome.excludePackages = (
    with pkgs;
    [
      gnome-tour
      # gnome-console
      xterm
      cheese # webcam tool
      gnome-music
      gnome-terminal
      # gedit # text editor
      epiphany # web browser
      geary # email reader
      evince # document viewer
      gnome-characters
      totem # video player
      tali # poker game
      iagno # go game
      hitori # sudoku game
      atomix # puzzle game
      nautilus
    ]
  );

  services.xserver.excludePackages = [ pkgs.xterm ];

  # system.autoUpgrade.enable = true;

  nix.gc.automatic = true;
  nix.gc.options = "--delete-older-than 60d";
  nix.gc.dates = "weekly";

  services.openssh = {
    enable = true;
    # require public key authentication for better security
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
    #permitRootLogin = "yes";
  };

  virtualisation.podman.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;

  # services.logind = {
  #   lidSwitch = "suspend-then-hibernate";
  #   # lidSwitch = "suspend";
  #   extraConfig = ''
  #     HandlePowerKey=poweroff
  #     IdleAction=suspend-then-hibernate
  #     IdleActionSec=2m
  #   '';
  #   # extraConfig = ''
  #   # HandlePowerKey=poweroff
  #   # IdleAction=suspend
  #   # IdleActionSec=2m
  #   # '';
  # };

  # systemd.sleep.extraConfig = "HibernateDelaySec=6h";

  hardware.bluetooth.enable = true;

  boot.tmp.cleanOnBoot = true;
  boot.extraModprobeConfig = ''
    # Function/media keys:
    #   0: Function keys only.
    #   1: Media keys by default.
    #   2: Function keys by default.
    options hid_apple fnmode=1
    # Fix tilde/backtick key.
    # options hid_apple iso_layout=0
    # Swap Alt key and Command key.
    options hid_apple swap_opt_cmd=1

    blacklist nouveau
    options nouveau modeset=0
  '';

  boot.blacklistedKernelModules = lib.mkIf (variants.hostName == "roblor-matebook") [ "nouveau" ];

  hardware.sensor.iio.enable = true;

  hardware.amdgpu.opencl.enable = (variants.hostName == "roblor-desktop");
  hardware.graphics =
    if (variants.hostName == "roblor-matebook") then
      {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver # Hardware video acceleration (VA-API)
          intel-vaapi-driver # Legacy VA-API driver (optional)
          libvdpau-va-gl # VDPAU driver (for apps like MPV)
          mesa # OpenGL/Vulkan support
        ];
      }
    else if (variants.hostName == "roblor-desktop") then
      {
        enable = true;
        enable32Bit = true;
        # extraPackages = with pkgs; [
        #   mesa # OpenGL drivers
        #   rocmPackages.clr.icd # AMD ROCm for compute (optional)
        # ];
      }
    else
      { };

  programs.hyprland = {
    enable = variants.hyprland;
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage =
      inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
  };
  services.upower.enable = true;
  security.pam.services.hyprlock = {
    text = ''
      auth include login
    '';
  };

  programs.fish.enable = true;

  services.power-profiles-daemon.enable = false;

  services.tlp = {
    enable = (variants.hostName == "roblor-matebook");
    settings = {
      CPU_BOOST_ON_AC = 0;
      CPU_BOOST_ON_BAT = 0;
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      START_CHARGE_THRESH_BAT0 = 85;
      STOP_CHARGE_THRESH_BAT0 = 90;
    };
  };

  hardware.acpilight.enable = (variants.hostName == "roblor-matebook");

  services.psd = {
    enable = true;
    resyncTimer = "1h";
  };

  services.zerotierone = {
    enable = false;
    joinNetworks =
      if (variants.hostName == "roblor-desktop") then
        [
          "8056c2e21c1d9f50"
        ]
      else
        [ ];
  };

  specialisation = lib.mkIf (variants.hostName == "roblor-matebook") {
    nvidia.configuration = {
      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        # Modesetting is required.
        modesetting.enable = true;
        # Nvidia power management. Experimental, and can cause sleep/suspend to fail.
        # Enable this if you have graphical corruption issues or application crashes after waking
        # up from sleep. This fixes it by saving the entire VRAM memory to /tmp/ instead
        # of just the bare essentials.
        powerManagement.enable = true;
        # Fine-grained power management. Turns off GPU when not in use.
        # Experimental and only works on modern Nvidia GPUs (Turing or newer).
        powerManagement.finegrained = true;
        # Use the NVidia open source kernel module (not to be confused with the
        # independent third-party "nouveau" open source driver).
        # Support is limited to the Turing and later architectures. Full list of
        # supported GPUs is at:
        # https://github.com/NVIDIA/open-gpu-kernel-modules#compatible-gpus
        # Only available from driver 515.43.04+
        # Currently alpha-quality/buggy, so false is currently the recommended setting.
        open = false;
        # Enable the Nvidia settings menu,
        # accessible via `nvidia-settings`.
        nvidiaSettings = true;
        # Optionally, you may need to select the appropriate driver version for your specific GPU.
        package = config.boot.kernelPackages.nvidiaPackages.production;
        # Nvidia Optimus PRIME. It is a technology developed by Nvidia to optimize
        # the power consumption and performance of laptops equipped with their GPUs.
        # It seamlessly switches between the integrated graphics,
        # usually from Intel, for lightweight tasks to save power,
        # and the discrete Nvidia GPU for performance-intensive tasks.
        prime = {
          offload = {
            enable = true;
            enableOffloadCmd = true;
          };
          nvidiaBusId = "PCI:1:0:0";
          intelBusId = "PCI:0:2:0";
        };
      };
    };
  };

  programs.steam.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  services.udev.packages = [
    (pkgs.writeTextFile {
      name = "dependable-embedded-systems";
      # source = ./udev/69-probe-rs.rules;
      text = builtins.readFile ./udev/69-probe-rs.rules;
      # text = ''
      #   SUBSYSTEMS=="usb", ATTRS{idVendor}=="303a", ATTRS{idProduct}=="1001", MODE="0660", GROUP="dialout"
      # '';

      destination = "/etc/udev/rules.d/69-probe-rs.rules";
    })
  ];

  # virtualisation.virtualbox.host.enable = true;
  # virtualisation.virtualbox.host.enableExtensionPack = true;

  # services.ollama = lib.mkIf (variants.hostName == "roblor-desktop") {
  #   enable = true;
  #   acceleration = "rocm";
  #   # rocmOverrideGfx = "12.0.1";
  #   environmentVariables = {
  #     OLLAMA_DEBUG = "1"; # Add or ensure this line is present
  #     # You might also want to add ROCm-specific debug variables:
  #     # HSA_ENABLE_SDMA = "0"; # Can sometimes help with stability/perf
  #     # HSA_ENABLE_COMPRESSION = "1"; # Can sometimes help with perf
  #     # AMD_LOG_LEVEL = "3"; # For very verbose AMD GPU driver logs
  #   };
  # };

  security.tpm2.enable = true;
  security.tpm2.pkcs11.enable = true;
  security.tpm2.tctiEnvironment.enable = true; # TPM2TOOLS_TCTI and TPM2_PKCS11_TCTI env variables

  services.sunshine = {
    enable = (variants.hostName == "roblor-desktop");
    autoStart = true;
    capSysAdmin = true; # only needed for Wayland -- omit this when using with Xorg
    openFirewall = true;
  };

  services.netbird = {
    enable = true;
  };

  # Abilita il demone di GNOME Keyring
  services.gnome.gnome-keyring.enable = true;

  # Assicurati che Polkit sia attivo (spesso necessario per la gestione dei segreti)
  security.polkit.enable = true;

  # --- PER IL LAPTOP (GDM) ---
  security.pam.services.gdm.enableGnomeKeyring = (variants.hostName == "roblor-matebook");
  # Su alcune versioni di NixOS/GDM è necessario anche questo modulo:
  security.pam.services.gdm-password.enableGnomeKeyring = (variants.hostName == "roblor-matebook");

  # --- PER IL DESKTOP (SDDM) ---
  security.pam.services.sddm.enableGnomeKeyring = (variants.hostName == "roblor-desktop");

  programs.seahorse.enable = true;

  age.secrets.ai_key = {
    file = ./secrets/ai_key.age;
    owner = "roblor";
    mode = "0400";
  };
}
