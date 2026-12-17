{ config, lib, pkgs, ... }:

{
  imports = [
    /etc/nixos/hardware-configuration.nix
  ];

  # ─────────────────────────────────────────────
  # Boot
  # ─────────────────────────────────────────────

  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 180;
  };

  # ─────────────────────────────────────────────
  # Networking & Locale
  # ─────────────────────────────────────────────

  networking = {
    hostName = "nixos";
    networkmanager.enable = true;
  };

  time.timeZone = "Asia/Riyadh";

  i18n.defaultLocale = "en_US.UTF-8";

  console = {
    # font = "Lat2-Terminus16";
    font = "ter-116n";
    keyMap = "us";
    packages = with pkgs; [
      terminus_font
    ];
  };

  # ─────────────────────────────────────────────
  # Hardware & Graphics
  # ─────────────────────────────────────────────

  hardware.cpu.intel.updateMicrocode = true;

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.xserver = {
    enable = false;
    videoDrivers = [ "nvidia" ];
  };

  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # ─────────────────────────────────────────────
  # Fonts
  # ─────────────────────────────────────────────

  fonts = {
    enableDefaultPackages = true;

    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.hack
      nerd-fonts.liberation

      noto-fonts
      noto-fonts-color-emoji
    ];
  };

  # ─────────────────────────────────────────────
  # Desktop Environment & Window Manager
  # ─────────────────────────────────────────────

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  services.displayManager.ly.enable = true;

  # XDG Desktop Portals
  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };

  # ─────────────────────────────────────────────
  # Audio
  # ─────────────────────────────────────────────

  services.pipewire = {
    enable = true;

    alsa = {
      enable = true;
      support32Bit = true;
    };

    pulse.enable = true;
  };

  security.rtkit.enable = true;

  # ─────────────────────────────────────────────
  # Security & Authentication
  # ─────────────────────────────────────────────

  security.polkit.enable = true;

  services.gnome.gnome-keyring.enable = true;

  security.pam.services = {
    ly.enableGnomeKeyring = true;
    login.enableGnomeKeyring = true;
  };


  # ─────────────────────────────────────────────
  # User Accounts
  # ─────────────────────────────────────────────

  users.users.alice = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "libvirtd"
    ];
  };

  # ─────────────────────────────────────────────
  # System Packages
  # ─────────────────────────────────────────────

  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [


    # Text Editors
    zed-editor

    # CLI essentials
    neovim
    vim
    git
    gh
    curl
    wget
    unzip
    zip
    gzip
    openssl

    # System monitoring & utilities
    btop
    fastfetch
    tmux
    stow
    tree

    # Browsers & applications
    chromium
    evince
    ente-auth
    _1password-gui
    gearlever

    # Appearance & desktop configuration
    adwaita-icon-theme
    dconf
    waypaper

    # Hyprland ecosystem
    ghostty
    waybar
    rofi
    mako
    swaybg
    grim
    slurp
    swappy
    wl-clipboard
    cliphist
    hyprpolkitagent

    # File manager & desktop integration
    nautilus
    xdg-utils
    xdg-user-dirs

    # Audio utilities
    alsa-utils
    wiremix
    pavucontrol
    networkmanagerapplet

    # Authentication & secrets
    seahorse
    libsecret
    gnome-keyring

    # Development tools
    nodejs
    tree-sitter
    lua-language-server
    nixd
    ripgrep
    fzf
    fd
    zoxide
    cloc

    # Rust
    rustup

    # C / C++ toolchain
    gcc
    gnumake
    binutils
    pkg-config
    ncurses
    autoconf
    libtool
    patch
    bison
    flex

    # AI
    chatgpt
    codex
  ];


  # ─────────────────────────────────────────────
  # GNOME Appearance (GTK)
  # ─────────────────────────────────────────────

  programs.dconf = {
    enable = true;

    profiles.user.databases = [{
      settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          gtk-theme = "Adwaita";
          icon-theme = "Adwaita";
        };
      };
    }];
  };

  # ─────────────────────────────────────────────
  # Environment Variables
  # ─────────────────────────────────────────────

  environment.sessionVariables = {
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
    NIXOS_OZONE_WL = "1";
    PATH = [ "$HOME/.cargo/bin" ];
  };

  # ─────────────────────────────────────────────
  # Bash
  # ─────────────────────────────────────────────

  programs.bash = {
    enable = true;
    completion.enable = true;

    promptInit = ''
      PS1='[\u@\h \W]\$ '
    '';

    interactiveShellInit = ''
      HISTCONTROL=ignoreboth
      HISTSIZE=5000
      HISTFILESIZE=10000

      shopt -s histappend
      shopt -s checkwinsize

      export PATH="$HOME/.cargo/bin:$PATH"

      eval "$(zoxide init bash --cmd cd)"
    '';

    shellAliases = {
      ls = "ls --color=auto";
      grep = "grep --color=auto";
      enix = "sudo -E nvim /etc/nixos/configuration.nix";
    };
  };

  # ─────────────────────────────────────────────
  # Memory Management
  # ─────────────────────────────────────────────

  systemd.oomd.enable = true;

  zramSwap = {
    enable = true;
    priority = 100;
    algorithm = "zstd";
  };

  # ─────────────────────────────────────────────
  # Virtualization
  # ─────────────────────────────────────────────

  virtualisation.libvirtd.enable = true;
  programs.nix-ld.enable = true;
  programs.virt-manager.enable = true;

  # ─────────────────────────────────────────────
  # NixOS Version
  # ─────────────────────────────────────────────

  system.stateVersion = "26.05";
}
