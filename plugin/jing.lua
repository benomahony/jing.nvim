if vim.g.loaded_jing then
  return
end
vim.g.loaded_jing = true

require("jing").setup()
