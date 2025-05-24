# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  # boot.loader.systemd-boot.enable = true;
  # boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub = {
    enable = true;
    zfsSupport = true;
    efiSupport = true;
    efiInstallAsRemovable = true;
    mirroredBoots = [
      { devices = [ "nodev"]; path = "/boot"; }
    ];
  };
  boot.extraModprobeConfig = ''
    options snd-intel-dspcfg dsp_driver=1
  '';
  
  networking.hostName = "nixos-galago-pro"; # Define your hostname.
  networking.hostId = "080327ed";
  # Pick only one of the below networking options.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.
  networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.

  # Set your time zone.
  services.automatic-timezoned.enable = true;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };
  
  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the Plasma 5 Desktop Environment.
  services.displayManager.sddm.enable = true; 
  services.desktopManager.plasma6.enable = true; 

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound.
  # sound.enable = true;
  # nixpkgs.config.pulseaudio = true; 
  
  # hardware.pulseaudio.enable = true;
  security.rtkit.enable = true; 
  services.pipewire = {
	enable = true; 
	alsa.enable = true; 
	alsa.support32Bit = true; 
	pulse.enable = true; 
  };
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;
  hardware.enableAllFirmware = true;
 
  # Enable bluetooth 
  hardware.bluetooth.enable = true; 
  hardware.bluetooth.powerOnBoot = true; 
 
  # Enable touchpad support (enabled default in most desktopManager).
  #services.xserver.libinput.enable = true;
  services.libinput.enable = true; 

  # zfs scrubbing & snapshotting 
  services.zfs.autoScrub.enable = true; 
  services.sanoid = {
	enable = true;
	templates.backup = {
		frequent_period = 15;
		frequently = 10;
		hourly = 36;
		daily = 30; 
		monthly = 3; 
		autosnap = true;
		autoprune = true;
	};
	datasets."zpool/home" = {
		useTemplate = ["backup"];
	};
  };
  # Define a user account. Don't forget to set a password with ‘passwd’.
  #users.mutableUsers = false; 
  users.users.jlmeek = {
     isNormalUser = true;
     description = "Jonathan L Meek";
     hashedPassword = "$6$/FsL1PpOQf5TbtDW$nOQrCbSOvXyMzvmOPtmwCdkbvgVslRWTZUwRdVrWNOe/CrVyegaWCe/nrxSwmQZj9F8iy7OTta.OJs/WqBEoV0";
     extraGroups = [ "wheel" "networkmanager" "lp" ]; # Enable ‘sudo’ for the user.
     packages = with pkgs; [
       firefox
       thunderbird-latest
       tree
       mutt
       kdePackages.kdeconnect-kde
       kdePackages.plasmatube
       kdePackages.yakuake
       kdePackages.kate
       hugo
       calibre
       w3m
       hut
       
     ];
   };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
   environment.systemPackages = with pkgs; [
     vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
     wget
     borgbackup
     git
     rclone
     kdePackages.skanlite
     sane-backends
     epsonscan2
     ntfs3g
     nvd
     obsidian
     python312Packages.python-lsp-server
     kdePackages.dragon
     kdePackages.calligra
     kdePackages.tokodon
     yaml-language-server
   ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };
  programs.steam.enable = true;

  # List services that you want to enable:
  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  networking.firewall.allowedTCPPortRanges = [
	{ from = 1714; to = 1764; }
  ];
  networking.firewall.allowedUDPPortRanges = [
	{ from = 1714; to = 1764; }
  ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "23.11"; # Did you read the comment?

}

