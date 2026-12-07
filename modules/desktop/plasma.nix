{ self, inputs, ... }: {
	flake.nixosModules.desktopPlasma = { pkgs, helpers, lib, ... }: {
		imports = [ inputs.recap.nixosModules.default ];

		services.desktopManager.plasma6.enable = true;
		services.displayManager.plasma-login-manager.enable = true;
		environment.plasma6.excludePackages = with pkgs.kdePackages; [
			elisa
			kate
			plasma-browser-integration
			qrca
			spectacle
		];

		# Enable KDE Connect
		programs.kdeconnect.enable = true;
		# Disable KDE PIM (Personal Information Management) applications
		programs.kde-pim.enable = false;
		networking.firewall = rec {
			allowedTCPPortRanges = [ { from = 1714; to = 1764; } ];
			allowedUDPPortRanges = allowedTCPPortRanges;
		};

		programs.partition-manager.enable = true;
		programs.recap = {
			enable = true;
			settings = {
				general.launch_at_login = true;
				capture.enter_action = "copy";
				shortcuts.capture_menu = "Super+Shift+S";
				shortcuts.history = "Super+Shift+Z";
			};
		};
		environment.systemPackages = with pkgs; [
			kdePackages.kamoso
			kdePackages.sddm-kcm # KDE SDDM Manager
			kdePackages.filelight
			kdePackages.ksystemlog
			kdePackages.isoimagewriter
			kdePackages.fcitx5-configtool
		];

		i18n.inputMethod = {
			enable = true;
			type = "fcitx5";
			fcitx5 = {
				waylandFrontend = true;
				addons = with pkgs; [
					kdePackages.fcitx5-qt
					qt6Packages.fcitx5-chinese-addons
					fcitx5-nord
				];
			};
		};

		# Screenshot config applied to all managed users via home-manager.
		home-manager.users = helpers.mapUsers (user: {
			programs.plasma.enable = true;
			
			programs.plasma.configFile.kwinrc = {
				Windows.PerOutputVirtualDesktops = true;
				EdgeBarrier.CornerBarrier = false;
				EdgeBarrier.EdgeBarrier = 0;
			};

			# Disable Baloo file indexing (file search isn't used).
			programs.plasma.configFile.baloofilerc."Basic Settings"."Indexing-Enabled" = false;

			xdg.configFile."autostart/waywallen.desktop" = {
				force = true;
				text = lib.generators.toINI {} {
					"Desktop Entry" = {
						Type = "Application";
						Name = "Waywallen";
						Exec = "waywallen --no-ui";
						Terminal = false;
						StartupNotify = false;
					};
				};
			};
		}) [];
	};
}
