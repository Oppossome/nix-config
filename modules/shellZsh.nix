{ self, inputs, ... }: {
	flake.nixosModules.shellZsh = { pkgs, ... }: {
		imports = [ inputs.nix-index-database.nixosModules.nix-index ];

		programs.direnv.enable = true;
		programs.nix-index-database.comma.enable = true;
		programs.zoxide = {
			enable = true;
			enableZshIntegration = true;
			flags = [ "--cmd cd" ];
		};

		programs.zsh = {
			enable = true;
			enableCompletion = true;
			autosuggestions.enable = true;
			interactiveShellInit = "meow -l";
			syntaxHighlighting.enable = true;

			histSize = 10000;
			histFile = "$HOME/.zsh_history";
			setOptions = [ "HIST_IGNORE_ALL_DUPS" ];

			ohMyZsh = {
				enable = true;
				plugins = [ "git" ];
				theme = "essembeh";
			};

		};

		environment.systemPackages = with pkgs; [
			bubblewrap
			fastfetch
			git
			jq
			meow
			ripgrep
			rtk
			socat
			tree
			yq
		];

		users.defaultUserShell = pkgs.zsh;
		environment.shells = [ pkgs.zsh ];
	};
}
