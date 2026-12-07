{ self, inputs, ... }: {
	flake.nixosModules.hostsCommon = { pkgs, lib, config, ... }: {
		imports = [ inputs.home-manager.nixosModules.home-manager ];

		# Raise the inotify watch limit to the amount recommended for development
		# tooling (VS Code, webpack, etc.).
		boot.kernel.sysctl."fs.inotify.max_user_watches" = 524288;

		# Home Manager
		home-manager.useGlobalPkgs = true;
		home-manager.useUserPackages = true;
		home-manager.sharedModules = [ inputs.plasma-manager.homeModules.plasma-manager ];

		# Locale and time
		i18n.defaultLocale = "en_US.UTF-8";
		time.timeZone = "America/New_York";

		# Nix configuration
		nix.settings.experimental-features = [ "nix-command" "flakes" ];
		nix.settings.auto-optimise-store = true;
		nix.daemonCPUSchedPolicy = "idle";
		nix.daemonIOSchedClass = "idle";
		nix.settings.substituters = [ "https://cache.lantian.pub/lantian" ];
		nix.settings.trusted-public-keys = [ "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=" ];
		nixpkgs.config.allowUnfree = true;
		nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];

		programs.appimage = {
			enable = true;
			binfmt = true;
		};
		# Run non-NixOS binaries that expect a standard dynamic loader
		programs.nix-ld = {
			enable = true;
			libraries = with pkgs; [
				zlib
				zstd
				stdenv.cc.cc
				curl
				openssl
				attr
				libssh
				bzip2
				libxml2
				acl
				libsodium
				util-linux
				xz
				systemd
			];
		};

		# Nix maintenance and updates
		system.autoUpgrade = {
			enable = true;
			flake = "/etc/nixos";
			upgrade = false;
			flags = [ "--print-build-logs" "--recreate-lock-file" ];
			dates = "02:00";
			randomizedDelaySec = "45min";
		};
		systemd.services.nixos-upgrade = {
			startLimitIntervalSec = 3600;
			startLimitBurst = 5;
			serviceConfig = {
				Restart = "on-failure";
				RestartSec = "5min";
			};
		};
		systemd.services.nixos-upgrade.environment.XDG_CONFIG_HOME = "${pkgs.writeTextDir "git/config" (lib.generators.toGitINI {
			safe.directory = "/etc/nixos";
			user.name = "nixos-upgrade";
			user.email = "root@${config.networking.hostName}";
			core.sharedRepository = "group";
		})}";

		# The CachyOS kernel enables zswap by default; with zram as the swap device
		# that compresses pages twice. Use zram alone.
		boot.kernelParams = [ "zswap.enabled=0" ];
		zramSwap.enable = true;

		# Audio stack.
		services.pulseaudio.enable = false;
		security.rtkit.enable = true;
		services.pipewire = {
			enable = true;
			alsa.enable = true;
			alsa.support32Bit = true;
			pulse.enable = true;
			# If you want to use JACK applications, uncomment this
			#jack.enable = true;
		};

		programs.nh = {
			enable = true;
			clean.enable = true;
			clean.extraArgs = "--keep-since 7d --keep 3";
			flake = "/etc/nixos"; # sets NH_OS_FLAKE variable for you
		};

		# Keep nixos config tree writable for wheel users
		system.activationScripts.nixosWheelOwnership.text = ''
			chgrp -R wheel /etc/nixos
			chmod -R g+rwX /etc/nixos
			chmod g+s /etc/nixos
		'';

		# Services
		services.printing.enable = true;
		services.avahi = {
			enable = true;
			nssmdns4 = true;
			openFirewall = true;
		};
	};
}
