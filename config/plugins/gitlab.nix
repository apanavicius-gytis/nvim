{ pkgs, gitlabNvim, ... }:
{
  # MR review: harrisoncramer/gitlab.nvim (not nixvim's `plugins.gitlab`, which is GitLab Duo).
  plugins.diffview.enable = true;

  extraPlugins = [
    gitlabNvim.gitlab-nvim
    pkgs.vimPlugins.nui-nvim
    pkgs.vimPlugins.plenary-nvim
  ];

  extraConfigLua = ''
    require("gitlab").setup({
      -- Prebuilt server from the flake; the plugin dir is read-only, so it can't build its own.
      server = { binary = "${gitlabNvim.gitlab-nvim-server}/bin/gitlab.nvim" },
      -- GITLAB_TOKEN if set, otherwise a personal access token (api scope) in ~/.config/gitlab.nvim/token.
      -- glab's token can't be reused: its OAuth login token is rejected by the plugin's server and expires.
      auth_provider = function()
        local token = vim.env.GITLAB_TOKEN
        if token == nil or token == "" then
          local path = vim.fn.expand("~/.config/gitlab.nvim/token")
          if vim.fn.filereadable(path) == 1 then
            token = vim.trim(table.concat(vim.fn.readfile(path), ""))
          end
        end
        if token == nil or token == "" then
          return nil, nil, "no GitLab token: set GITLAB_TOKEN or write one to ~/.config/gitlab.nvim/token"
        end
        return token, "https://gitlab.com", nil
      end,
    })
  '';
}
