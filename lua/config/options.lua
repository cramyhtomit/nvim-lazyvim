vim.opt.clipboard = "unnamedplus"

if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
  local ok, osc52 = pcall(require, "vim.ui.clipboard.osc52")
  if ok then
    -- Keep local paste and deletes independent of terminal clipboard reads.
    vim.opt.clipboard = ""
    vim.api.nvim_create_autocmd("TextYankPost", {
      group = vim.api.nvim_create_augroup("SSHClipboard", { clear = true }),
      callback = function()
        local event = vim.v.event
        if event.operator == "y" and event.regname == "" then
          osc52.copy("+")(event.regcontents)
        end
      end,
    })
    vim.g.clipboard = {
      name = "OSC 52",
      copy = {
        ["+"] = osc52.copy("+"),
        ["*"] = osc52.copy("*"),
      },
      paste = {
        ["+"] = osc52.paste("+"),
        ["*"] = osc52.paste("*"),
      },
    }
  end
end
