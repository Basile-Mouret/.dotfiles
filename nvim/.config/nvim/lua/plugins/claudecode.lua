-- ~/.config/nvim/lua/plugins/claudecode.lua
-- Claude Code integration (same protocol as the VS Code / JetBrains extensions):
-- Claude sees the current file/selection and proposes edits as native diffs.

return {
  "coder/claudecode.nvim",
  cmd = {
    "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSend", "ClaudeCodeAdd",
    "ClaudeCodeTreeAdd", "ClaudeCodeSelectModel", "ClaudeCodeDiffAccept", "ClaudeCodeDiffDeny",
  },
  opts = {
    terminal = {
      provider = "native", -- built-in terminal split, no snacks.nvim needed
      split_side = "right",
      split_width_percentage = 0.35,
    },
  },
  config = function(_, opts)
    require("claudecode").setup(opts)

    -- <Esc><Esc> leaves terminal mode in the Claude window
    vim.api.nvim_create_autocmd("TermOpen", {
      pattern = "term://*claude*",
      callback = function(event)
        vim.keymap.set("t", "<Esc><Esc>", [[<C-\><C-n>]], {
          buffer = event.buf,
          desc = "Claude terminal normal mode",
        })
      end,
    })
  end,
  keys = {
    { "<leader>a",  nil, desc = "Claude Code" },
    { "<leader>ac", "<cmd>ClaudeCode<cr>",            desc = "Toggle Claude" },
    { "<leader>af", "<cmd>ClaudeCodeFocus<cr>",       desc = "Focus Claude" },
    { "<leader>ar", "<cmd>ClaudeCode --resume<cr>",   desc = "Resume Claude session" },
    { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue last Claude session" },
    { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
    { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>",       desc = "Add current buffer to Claude" },
    { "<leader>as", "<cmd>ClaudeCodeSend<cr>",        mode = "v", desc = "Send selection to Claude" },
    { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>",  desc = "Accept Claude diff" },
    { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>",    desc = "Reject Claude diff" },
  },
}
