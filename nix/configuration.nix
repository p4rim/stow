{ config, lib, pkgs, ... }:

{
  imports =
    [ 
      ./hardware-configuration.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; 

  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Riyadh";

  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    keyMap = "us";
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  users.users.alice = {
    isNormalUser = true;
    extraGroups = [ "wheel" "libvirtd" ]; 
  };

  environment.systemPackages = with pkgs; [
	neovim
	git
	gh
	btop
	fastfetch
	curl
	wget
	tmux
	stow
	chromium
  evince
  alsa-utils

	adwaita-icon-theme
	dconf

	unzip
	zip
	gzip

  ente-auth
  _1password-gui



	vim

  waypaper

  lua-language-server
  gearlever
  flatpak


	# hyprland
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
	nautilus
	wiremix
	pavucontrol
	networkmanagerapplet
	xdg-desktop-portal-gtk
	xdg-desktop-portal
	xdg-utils
	xdg-user-dirs

	nodejs
	tree-sitter
	tree
	
  nerd-fonts.jetbrains-mono
  nerd-fonts.hack
  nerd-fonts.liberation

	
  seahorse
  libsecret
  gnome-keyring


	openssl

  ripgrep
  fzf
  fd
	# Rust
	rustup

	# idk
	gcc
	gnumake
	binutils
	pkg-config
	autoconf
	libtool
	patch
	bison
	flex
  ];

  nixpkgs.config.allowUnfree = true;

  hardware.cpu.intel.updateMicrocode = true;
  
  hardware.graphics = {
	enable = true;
	enable32Bit = true;
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
	open = true;
	modesetting.enable = true;
	nvidiaSettings = true;
	package = config.boot.kernelPackages.nvidiaPackages.stable;
  };
  


  services = {
    desktopManager.plasma6.enable = true;
  };

  programs.hyprland = {
  	enable = true;
  	xwayland.enable = true;
  };

  programs.dconf.enable = true;


  services.displayManager.ly.enable = true;
  services.xserver.enable = false;

  security.polkit.enable = true;
  services.gnome.gnome-keyring.enable = true;

  security.pam.services.ly.enableGnomeKeyring = true;
  security.pam.services.login.enableGnomeKeyring = true;

  environment.sessionVariables = {
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE= "24";
  	NIXOS_OZONE_WL = "1";
    PATH = [ "$HOME/.cargo/bin" ];
  };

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
    '';

    shellAliases = {
      ls = "ls --color=auto";
      grep = "grep --color=auto";
    };
  };

  programs.bash.shellAliases = {
    enix= "sudo -E nvim /etc/nixos/configuration.nix";

  };

  # -- Zram
  
  systemd.oomd.enable = true;
  
  zramSwap = {
    enable = true;
    priority = 100;
    algorithm = "zstd"; 
  };

  # virtualization
  virtualisation.libvirtd.enable = true; 
  programs.virt-manager.enable = true;


  # -- kernel Swappiness
  boot.kernel.sysctl."vm.swappiness" = 180;

  system.stateVersion = "26.05"; 

}

