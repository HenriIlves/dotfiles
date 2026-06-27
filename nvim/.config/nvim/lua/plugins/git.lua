return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        add          = { text = "▎" },
        change       = { text = "▎" },
        delete       = { text = "" },
        topdelete    = { text = "" },
        changedelete = { text = "▎" },
        untracked    = { text = "▎" },
      },
      on_attach = function(bufnr)
        local gs = package.loaded.gitsigns
        local map = function(mode, l, r, desc)
          vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc })
        end

        -- Navigation
        map("n", "]h", gs.next_hunk,     "Next Hunk")
        map("n", "[h", gs.prev_hunk,     "Prev Hunk")

        -- Actions
        map("n", "<leader>gs", gs.stage_hunk,                                          "Stage Hunk")
        map("n", "<leader>gr", gs.reset_hunk,                                          "Reset Hunk")
        map("n", "<leader>gS", gs.stage_buffer,                                        "Stage Buffer")
        map("n", "<leader>gu", gs.undo_stage_hunk,                                     "Undo Stage Hunk")
        map("n", "<leader>gR", gs.reset_buffer,                                        "Reset Buffer")
        map("n", "<leader>gp", gs.preview_hunk,                                        "Preview Hunk")
        map("n", "<leader>gb", function() gs.blame_line({ full = true }) end,          "Blame Line")
        map("n", "<leader>gd", gs.diffthis,                                            "Diff This")
        map("n", "<leader>gD", function() gs.diffthis("~") end,                        "Diff This ~")

        -- Text object
        map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "Select Hunk")
      end,
    },
  },
  {
    "tpope/vim-fugitive",
    cmd = { "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Gread", "Gwrite", "GBrowse" },
    keys = {
      { "<leader>gg", "<cmd>Git<cr>",               desc = "Git Status" },
      { "<leader>gl", "<cmd>Git log --oneline<cr>", desc = "Git Log" },
    },
  },
}
