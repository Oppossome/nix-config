{ self, inputs, ... }: {
	flake.nixosModules.programsDevelopmentVSCode = { pkgs, ... }: {
		environment.systemPackages = [
			pkgs.vscode
		];
	};
}
