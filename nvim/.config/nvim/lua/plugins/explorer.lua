return {
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Open parent directory" },
    },
    opts = {
      default_file_explorer = true,
      columns = { "icon", "permissions", "size", "mtime" },
      view_options = {
        show_hidden = false,
        is_always_hidden = function(name)
          return name == ".git" or name == ".DS_Store"
        end,
      },
      float = {
        padding = 2,
        border = "rounded",
      },
      keymaps = {
        ["g?"]   = "actions.show_help",
        ["<CR>"] = "actions.select",
        ["-"]    = "actions.parent",
        ["_"]    = "actions.open_cwd",
        ["`"]    = "actions.cd",
        ["gs"]   = "actions.change_sort",
        ["gx"]   = "actions.open_external",
        ["g."]   = "actions.toggle_hidden",
        ["<C-s>"] = "actions.select_vsplit",
        ["<C-h>"] = "actions.select_split",
      },
    },
  },
}
