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
      -- GITLAB_TOKEN if set, otherwise the token glab is logged in with.
      auth_provider = function()
        local token = vim.env.GITLAB_TOKEN
        if token == nil or token == "" then
          local out = vim.fn.system({ "glab", "config", "get", "token", "--host", "gitlab.com" })
          if vim.v.shell_error == 0 then
            token = vim.trim(out)
          end
        end
        return token, "https://gitlab.com", nil
      end,
    })
  '';
}
