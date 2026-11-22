{ pkgs, ... }:
{
  # gopls pulls in Go (dependencies.go). Put it at the end of PATH, not the front, so a project's
  # own Go (from its flake via direnv) wins and nvim's is only a fallback. Otherwise gopls loads
  # packages with nvim's pinned Go and fails on projects that need a newer one
  # ("go.mod requires go >= …; GOTOOLCHAIN=local").
  dependencies.go.packageFallback = true;

  extraPackages = [
    pkgs.gotools
    pkgs.lazygit
    pkgs.mariadb.client
  ];
}
