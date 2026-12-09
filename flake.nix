{
  description = "deCort.tech NeoVim configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixvim = {
      url = "github:nix-community/nixvim";
    };
    pre-commit-hooks = {
      url = "github:cachix/pre-commit-hooks.nix";
    };
    # GitLab MR review (harrisoncramer/gitlab.nvim); not in nixpkgs, the repo's flake builds the plugin and its Go server.
    gitlab-nvim = {
      url = "github:harrisoncramer/gitlab.nvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixvim,
      flake-parts,
      pre-commit-hooks,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-linux"
        "x86_64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];

      perSystem =
        {
          system,
          pkgs,
          self',
          lib,
          ...
        }:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
          nixvim' = nixvim.legacyPackages.${system};
          nvim = nixvim'.makeNixvimWithModule {
            inherit pkgs;
            extraSpecialArgs = {
              gitlabNvim = inputs.gitlab-nvim.packages.${system};
            };
            module =
              { pkgs, ... }:
              {
                imports = [ ./config ];
                clipboard.providers.wl-copy.enable = false;
                extraPackages = with pkgs; [
                ];
                extraConfigLua = ''
                  vim.g.db_ui_use_nerd_fonts = 1
                '';
              };
          };
        in
        {
          checks = {
            default = pkgs.nixvimLib.check.mkTestDerivationFromNvim {
              inherit nvim;
              name = "A nixvim configuration";
            };
            pre-commit-check = pre-commit-hooks.lib.${system}.run {
              src = ./.;
              hooks = {
                statix.enable = true;
                nixfmt-rfc-style.enable = true;
              };
            };
          };

          formatter = pkgs.nixfmt-rfc-style;
          packages.default = nvim;

          devShells = {
            default =
              with pkgs;
              mkShell {
                buildInputs = [ lazygit ];
                shellHook = ''
                  ${toString self'.checks.pre-commit-check.shellHook}
                '';
              };
          };
        };
    };
}
