{
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
		flake-parts.url = "github:hercules-ci/flake-parts";
		import-tree.url = "github:denful/import-tree";

		home-manager = {
			url = "github:nix-community/home-manager";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		plasma-manager = {
			url = "github:nix-community/plasma-manager";
			inputs.nixpkgs.follows = "nixpkgs";
			inputs.home-manager.follows = "home-manager";
		};

		nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
		nixos-hardware.url = "github:NixOS/nixos-hardware";
		nix-index-database = {
			url = "github:nix-community/nix-index-database";
			inputs.nixpkgs.follows = "nixpkgs";
		};

		nix-flatpak.url = "github:gmodena/nix-flatpak";
		llm-agents = {
			url = "github:numtide/llm-agents.nix";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		recap = {
			url = "github:Oppossome/recap-qt";
			inputs.nixpkgs.follows = "nixpkgs";
		};
		zen-browser = {
			url = "github:youwen5/zen-browser-flake";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	};
	outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; }
	(inputs.import-tree ./modules);
}
