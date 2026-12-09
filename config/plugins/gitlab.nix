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
      -- Right side of the review diff is the real working-tree file (when the MR head is checked out and the tree
      -- is clean), so LSP attaches there and gd/gr/hover/diagnostics work.
      reviewer_settings = { diffview = { imply_local = true } },
      -- GITLAB_TOKEN if set, otherwise the gitlab.com password (a personal access token) from ~/.netrc.
      -- glab's token can't be reused: its OAuth login token is rejected by the plugin's server and expires.
      auth_provider = function()
        local token = vim.env.GITLAB_TOKEN
        if token == nil or token == "" then
          local path = vim.fn.expand("~/.netrc")
          if vim.fn.filereadable(path) == 1 then
            local words = vim.split(table.concat(vim.fn.readfile(path), " "), "%s+", { trimempty = true })
            local in_gitlab = false
            for i, word in ipairs(words) do
              if word == "machine" then
                in_gitlab = words[i + 1] == "gitlab.com"
              elseif in_gitlab and word == "password" then
                token = words[i + 1]
                break
              end
            end
          end
        end
        if token == nil or token == "" then
          return nil, nil, "no GitLab token: set GITLAB_TOKEN or add gitlab.com to ~/.netrc"
        end
        return token, "https://gitlab.com", nil
      end,
    })
  '';
}
