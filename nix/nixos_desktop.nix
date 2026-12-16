{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ./nixos.nix
    ./base.nix
    ./Other/nixos_desktop_hardware.nix
    ./Other/home_assistant.nix
    ./Other/yubal.nix
    ./Other/matter_server.nix
  ];

  _module.args = {
    firefoxProfile = "desktop-profile";
    hostName = "NixOS-Desktop";
    thunderboltAddress = "10.0.0.3/24";
  };

  services = {
    atuin = {
      enable = true;
      host = "0.0.0.0";
      openRegistration = false;
    };
    navidrome = {
      enable = true;
      settings.Address = "0.0.0.0";
      settings.MusicFolder = "/home/yousuf/Music";
    };
    immich = {
      enable = true;
      host = "0.0.0.0";
      accelerationDevices = null;
    };
    linkwarden = {
      enable = true;
      secretFiles.NEXTAUTH_SECRET = config.sops.secrets."NEXTAUTH_SECRET".path;
      enableRegistration = true;
      environment = {
        NEXTAUTH_URL = "http://localhost:3000/api/v1/auth";
      };
    };
  };

  users.users.immich.extraGroups = [
    "video"
    "render"
  ];

  programs = {
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        config.boot.kernelPackages.nvidia_x11
        # ComfyUI packages
        libxcb
        libX11
        libXext
        libXrender
        libGL
        libGLU
        glib
        stdenv.cc.cc.lib
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    pkgs.rust-bin.stable.latest.default
    nasm
    cmake
  ];

  systemd = {
    timers.update-containers = {
      timerConfig = {
        Unit = "update-containers.service";
        OnCalendar = "daily";
      };
      wantedBy = [ "timers.target" ];
    };
    services = {
      navidrome.serviceConfig.ProtectHome = lib.mkForce "tmpfs";
      update-containers.serviceConfig = {
        Type = "oneshot";
        ExecStart = lib.getExe (
          pkgs.writeShellScriptBin "update-containers" ''
            images=$(${pkgs.podman}/bin/podman ps -a --format="{{.Image}}" | sort -u)
            for image in $images; do
              ${pkgs.podman}/bin/podman pull "$image"
            done
          ''
        );
      };
    };
    user.services.comfyui = {
      script = "${pkgs.fish}/bin/fish /home/yousuf/.local/share/chezmoi/dot_config/fish/functions/comfyui.fish";
      serviceConfig = {
        User = "yousuf";
        Restart = "on-failure";
      };
      path = [
        pkgs.fish
        pkgs.uv
      ];
      wantedBy = [ "default.target" ];
    };
  };

  sops.secrets.NEXTAUTH_SECRET.owner = config.services.linkwarden.user;

  programs.direnv = {
    nix-direnv.enable = true;
    enable = true;
  };

  services.xserver = {
    enable = true;
    videoDrivers = [ "nvidia" ];
  };

  hardware.nvidia = {
    powerManagement.enable = true;
    nvidiaSettings = true;
    open = true;
  };

  nixpkgs.config.cudaSupport = true;
}
