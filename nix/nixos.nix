{
  config,
  pkgs,
  inputs,
  lib,
  vars,
  thunderboltAddress,
  hostName,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    inputs.nix-flatpak.nixosModules.nix-flatpak
    inputs.sops-nix.nixosModules.sops
    inputs.nix-index-database.nixosModules.default
  ];

  # Packages
  environment = {
    systemPackages = with pkgs; [
      # Apps
      gparted
      # ulauncher
      font-manager
      vivaldi
      # birdtray
      (rofi.override {
        plugins = [
          rofi-file-browser
          webp-pixbuf-loader
        ];
      })
      gdk-pixbuf
      webp-pixbuf-loader
      prusa-slicer
      librepods
      nemo
      dolphin-emu
      obsidian
      nvitop
      kdePackages.kde-dev-utils
      plasma-panel-colorizer
      # activitywatch
      # kdotool
      libreoffice
      qview
      mousai
      rmg-wayland
      mullvad-browser
      vopono
      wireguard-tools

      # inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default

      rustdesk-flutter
      lutris
      wineWow64Packages.waylandFull

      # Command Line Tools / CLIs
      trashy
      rofimoji
      hyprpicker
      snapper
      wl-clipboard
      slurp
      # Command Line Apps / CLI Apps
      wf-recorder
      grim
      quickshell
      compose2nix
      usbutils
      tesseract

      discordchatexporter-desktop

      # Misc Packages
      apple-cursor
      xdg-desktop-portal-hyprland
      xdg-desktop-portal
      widevine-cdm
      ddcutil
      libnotify
      dconf

      # Flakes
      inputs.hyprland-contrib.packages.${stdenv.hostPlatform.system}.grimblast
      inputs.hyprland-contrib.packages.${stdenv.hostPlatform.system}.shellevents
      inputs.awww.packages.${stdenv.hostPlatform.system}.awww
      inputs.aw-hyprland.packages.${stdenv.hostPlatform.system}.aw-watcher-window-hyprland
      inputs.hyprfloat.packages.${stdenv.hostPlatform.system}.default

      # KDE Packages
      kdePackages.extra-cmake-modules

      # System Tools
      btrfs-progs
      compsize
      gnome-keyring
    ];
    etc."keyd/default.conf".text = ''
      [ids]
      046d:c24d:61c4abd0	
      0001:0001:09b4e68d

      [main]
      capslock = esc
      leftshift = capslock
      leftmeta = leftalt
      leftalt  = leftcontrol
      rightalt = leftshift
      rightcontrol = leftmeta
      leftshift+leftmeta+f23 = leftmeta

      [meta]
      h = left
      j = down
      k = up
      l = right

      [alt+meta]
      h = C-pageup
      l = C-pagedown
    '';
    variables = {
      GRIMBLAST_HIDE_CURSOR = "0";
      SOPS_AGE_KEY_FILE = "/home/yousuf/Sync/Misc/age-keys.txt";
      SLURP_ARGS = "-B 00000000 -b 00000000 -c 80808080 -w 2";
      MANPAGER = "nvim +Man!";
      EDITOR = "nvim";
      HOUR = "5";
      PYTHON_HISTORY = "/home/yousuf/.local/share/python/history";
      PSQL_HISTORY = "/home/yousuf/.local/share/.psql_history";
      GTK2_RC_FILES = "/home/yousuf/.config/gtkrc-2.0";
      TRITON_CACHE_DIR = "/home/yousuf/.local/share/triton/";
      GIT_CONFIG_GLOBAL = "/home/yousuf/.config/.gitconfig";
    };
  };

  programs = {
    appimage = {
      enable = true;
      binfmt = true;
    };
    ydotool.enable = true;
    firefox = {
      enable = true;
      autoConfig = builtins.readFile (
        builtins.fetchurl {
          url = "https://raw.githubusercontent.com/MrOtherGuy/fx-autoconfig/master/program/config.js";
          sha256 = "1mx679fbc4d9x4bnqajqx5a95y1lfasvf90pbqkh9sm3ch945p40";
        }
      );
    };
    nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--optimise";
      flake = "/home/yousuf/.local/share/chezmoi";
    };
    # Hyprland config
    hyprland = {
      withUWSM = true;
      enable = true;
    };
    hyprlock.enable = true;
    uwsm.enable = true;
    uwsm.waylandCompositors = {
      hyprland = {
        prettyName = "Hyprland";
        comment = "Hyprland compositor managed by UWSM";
        binPath = "/run/current-system/sw/bin/start-hyprland";
      };
    };
  };

  home-manager = {
    sharedModules = [ ];
    users.yousuf =
      {
        config,
        pkgs,
        ...
      }:
      {
        home = {
          file.".local/share/fonts".source = config.lib.file.mkOutOfStoreSymlink "/home/yousuf/Sync/Fonts/";
          pointerCursor = {
            enable = true;
            gtk.enable = true;
            package = pkgs.apple-cursor;
            name = "macOS";
            size = 22;
            x11.enable = true;
            x11.defaultCursor = "macOS";
          };
        };
        services.darkman = {
          enable = false;
          lightModeScripts.gtk-theme = ''
            ${pkgs.dconf}/bin/dconf write \
                /org/gnome/desktop/interface/color-scheme "'prefer-light'"
          '';
          darkModeScripts.gtk-theme = ''
            ${pkgs.dconf}/bin/dconf write \
                /org/gnome/desktop/interface/color-scheme "'prefer-dark'"
          '';
          settings = {
            lat = 42.3;
            long = -71.1;
            usegeoclue = false;
            dbusserver = true;
            portal = true;
          };
        };
      };
  };

  services = {
    # App services
    keyd.enable = true;
    libinput.enable = true;
    tailscale.enable = true;
    espanso = {
      enable = true;
      package = pkgs.espanso-wayland;
    };
    flatpak = {
      enable = true;
      update.auto = {
        enable = true;
        onCalendar = "daily";
      };
      packages = [
        "com.github.tchx84.Flatseal"
        "eu.betterbird.Betterbird"
        "re.fossplant.songrec"
        "org.vinegarhq.Sober"
      ];
    };
    syncthing = {
      enable = true;
      openDefaultPorts = true;
      user = "yousuf";
      dataDir = "/home/yousuf/.config/syncthing";
      configDir = "/home/yousuf/.config/syncthing/.config";
    };
    hardware.openrgb.enable = true;
    hardware.bolt.enable = true;
    # Desktop Services
    desktopManager.plasma6.enable = true;
    displayManager = {
      # defaultSession = "hyprland-uwsm";
      # sddm.enable = true;
      defaultSession = "plasma";
      plasma-login-manager.enable = true;
      autoLogin.user = "yousuf";
    };
    # System services
    fwupd.enable = true;
    pipewire.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;
    automatic-timezoned.enable = true;
    udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="thunderbolt", ATTR{authorized}=="0", ATTR{authorized}="1"
      # From https://github.com/espanso/espanso/issues/2609 and waiting for https://github.com/espanso/espanso/pull/2857
      KERNEL=="event*", SUBSYSTEM=="input", ACTION=="add", SUBSYSTEMS=="usb", ENV{ID_INPUT}=="1", RUN+="${pkgs.procps}/bin/pkill espanso"
    '';
    # Filesystem services
    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };
    beesd.filesystems = {
      root = {
        spec = "LABEL=root";
        hashTableSizeMB = 2048;
        verbosity = "crit";
        extraOptions = [
          "--loadavg-target"
          "5.0"
        ];
      };
    };
  };

  systemd = {
    # user.timers."wallpaper" = {
    #   wantedBy = [ "timers.target" ];
    #   timerConfig = {
    #     Unit = "wallpaper.service";
    #     OnCalendar = "minutely";
    #     OnBootSec = "1s";
    #   };
    # };
    services = {
      vopono = {
        description = "Vopono root daemon";
        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];
        requires = [ "network.target" ];
        environment.RUST_LOG = "info";
        serviceConfig = {
          Type = "simple";
          ExecStart = "${pkgs.vopono}/bin/vopono daemon";
          Restart = "on-failure";
          RestartSec = "2s";
        };
        path = with pkgs; [
          iproute2
          iptables
          procps
          coreutils
          bash
          wireguard-tools
        ];
      };
    };
    user.services = {
      # From https://github.com/espanso/espanso/issues/2609 and waiting for https://github.com/espanso/espanso/pull/2857
      "espanso".serviceConfig.Restart = lib.mkForce "always";
      "dotfiles" = {
        script = "${pkgs.watchexec}/bin/watchexec -w /home/yousuf/.local/share/chezmoi/ ${pkgs.chezmoi}/bin/chezmoi apply --force";
        serviceConfig = {
          User = "yousuf";
          Restart = "on-failure";
        };
        wantedBy = [ "default.target" ];
      };
      "wallpaper" = {
        wantedBy = lib.mkForce [ ];
        script = "${pkgs.fish}/bin/fish /home/yousuf/.local/share/chezmoi/scripts/wallpaper_cycle.fish";
        serviceConfig = {
          User = "yousuf";
        };
      };
    };
  };

  services.samba = {
    package = pkgs.samba4Full;
    usershares.enable = true;
    enable = true;
    openFirewall = true;
    settings = {
      homes = {
        comment = "Homes Directories";
        "valid users" = "%S";
        "read only" = "no";
        "create mask" = "0700";
        "directory mask" = "0700";
      };
      global = {
        "server signing" = "disabled";
        "min receivefile size" = 16384;
        "vfs objects" = "catia fruit streams_xattr";
        "fruit:metadata" = "stream";
        "fruit:model" = "MacSamba";
        "fruit:nfs_aces" = "no";
        "fruit:wipe_intentionally_left_blank_rfork" = "yes";
        "fruit:delete_empty_adfiles" = "yes";
        "fruit:posix_rename" = "yes";
        "fruit:resource" = "stream";
      };
    };
  };

  nix.settings = {
    download-buffer-size = 524288000;
    trusted-users = [
      "@wheel"
      "yousuf"
    ];
    # Cache substitutes
    substituters = [
      "https://hyprland.cachix.org"
      "https://cache.nixos-cuda.org"
      "https://cache.flox.dev"
      "https://nix-community.cachix.org"
      "https://noctalia.cachix.org"
    ];
    trusted-substituters = [
      "https://hyprland.cachix.org"
      "https://cache.nixos-cuda.org"
      "https://cache.flox.dev"
    ];
    trusted-public-keys = [
      "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs"
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  services.hypridle.enable = true;

  sops = {
    age.keyFile = "/home/yousuf/Sync/Misc/age-keys.txt";
    defaultSopsFile = ./Other/secrets.yaml;
    secrets.YOUSUFS_PASSWORD.neededForUsers = true;
  };

  networking = {
    hostName = hostName;
    networkmanager.enable = true;
    networkmanager.wifi.backend = "iwd";
    firewall.checkReversePath = false;
    wireless.iwd.enable = true;
    # Thunderbolt networking
    firewall.trustedInterfaces = [ "thunderbolt+" ];
    networkmanager.unmanaged = [
      "interface-name:thunderbolt*"
      "interface-name:vo_*"
      "interface-name:enp*u*"
    ];
  };

  systemd.network = {
    enable = true;
    wait-online.enable = false;
    netdevs."30-tbbr0" = {
      netdevConfig = {
        Kind = "bridge";
        Name = "tbbr0";
        MTUBytes = "65518";
      };
      bridgeConfig.STP = true;
    };
    networks."40-thunderbolt" = {
      matchConfig.Name = "thunderbolt*";
      networkConfig.Bridge = "tbbr0";
      linkConfig.MTUBytes = "65518";
    };
    networks."41-tbbr0" = {
      matchConfig.Name = "tbbr0";
      address = [ thunderboltAddress ];
    };
  };

  fonts = {
    enableDefaultPackages = true;
    enableGhostscriptFonts = true;
    packages = [ pkgs.nerd-fonts.martian-mono ];
    fontconfig = {
      useEmbeddedBitmaps = true;
      defaultFonts = {
        sansSerif = [ vars.sans-serif-font ];
        monospace = [ vars.monospace-font ];
        emoji = [ vars.emoji-font ];
      };
      localConf = ''
        <?xml version='1.0'?>
        <!DOCTYPE fontconfig SYSTEM 'urn:fontconfig:fonts.dtd'>
        <fontconfig>
          <match>
            <test name="family">
              <string>sans-serif</string>
            </test>
            <edit name="weight" mode="assign">
              <const>medium</const>
            </edit>
          </match>
        </fontconfig>
      '';
    };
  };

  users.users.yousuf = {
    isNormalUser = true;
    home = "/home/yousuf";
    hashedPasswordFile = config.sops.secrets.YOUSUFS_PASSWORD.path;
    extraGroups = [
      "samba"
      "networkmanager"
      "wheel"
      "keyd"
      "input"
      "uinput"
      "ydotool"
      "i2c"
      "docker"
    ];
  };

  security = {
    sudo-rs.enable = true;
    polkit.extraConfig = ''
        /* Allow local users to mount system disks */
        polkit.addRule(function(action, subject) {
          if ( subject.local && action.id == "org.freedesktop.udisks2.filesystem-mount-system") {
            return polkit.Result.YES;
          }
      });
    '';
  };

  swapDevices = [
    {
      device = "/swap/swapfile";
      size = 32 * 1024;
    }
  ];

  boot = {
    supportedFilesystems = {
      exfat = true;
      btrfs = true;
      ntfs = true;
      nfs = true;
    };
    loader = {
      efi.canTouchEfiVariables = true;
      systemd-boot.enable = true;
      timeout = 0;
    };
    # Silent boot
    plymouth.enable = true;
    consoleLogLevel = 0;
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      # Zswap
      "zswap.enabled=1"
      "zswap.compressor=zstd"
      "zswap.zpool=zsmalloc"
      "zswap.max_pool_percent=200"
      "zswap.shrinker_enabled=1"
      # Silent boot parameters
      "quiet"
      "splash"
      "rd.systemd.show_status=false"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
      "boot.shell_on_fail"
    ];
  };

  hardware = {
    keyboard.qmk.enable = true;
    bluetooth.enable = true;
    graphics.enable = true;
    graphics.enable32Bit = true;
    i2c.enable = true;
    enableRedistributableFirmware = true;
    enableAllFirmware = lib.mkDefault true;
  };

  system.stateVersion = "26.05";
}
