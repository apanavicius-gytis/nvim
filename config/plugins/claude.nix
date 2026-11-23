{
  plugins.claude-code = {
    enable = true;
    settings = {
      window.position = "vertical";
    };
  };

  # The plugin pulls in pkgs.claude-code (dependencies.claude-code). Put it at the end of PATH so
  # the system's own `claude` wins and the flake's copy is only a fallback.
  dependencies.claude-code.packageFallback = true;
}
