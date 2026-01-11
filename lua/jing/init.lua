local M = {}

local ns = vim.api.nvim_create_namespace("jing")
local schema_map = {}
local enabled = true

local function parse_schemas_xml()
  local cwd = vim.fn.getcwd()
  local schemas_xml = cwd .. "/schemas.xml"
  local file = io.open(schemas_xml, "r")
  if not file then return end
  
  schema_map = {}
  for line in file:lines() do
    local element, schema = line:match('<documentElement localName="([^"]+)" uri="([^"]+)"')
    if element and schema then
      schema_map[element] = cwd .. "/" .. schema
    end
    
    local resource, schema_uri = line:match('<uri resource="([^"]+)" uri="([^"]+)"')
    if resource and schema_uri then
      schema_map["__file:" .. resource] = cwd .. "/" .. schema_uri
    end
  end
  file:close()
end

local function get_root_element(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, 50, false)
  for _, line in ipairs(lines) do
    local root = line:match("^%s*<([%w%-]+)")
    if root then return root end
  end
end

local function parse_jing_output(output)
  local diagnostics = {}
  for line in output:gmatch("[^\n]+") do
    local file, lnum, col, msg = line:match("([^:]+):(%d+):(%d+):%s*(.+)")
    if lnum then
      table.insert(diagnostics, {
        lnum = tonumber(lnum) - 1,
        col = tonumber(col) - 1,
        message = msg,
        severity = vim.diagnostic.severity.ERROR,
      })
    end
  end
  return diagnostics
end

local function validate(bufnr)
  if not enabled then return end
  
  local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
  local root = get_root_element(bufnr)
  local schema = schema_map["__file:" .. filename] or schema_map[root]
  
  if not schema then return end
  
  local file = vim.api.nvim_buf_get_name(bufnr)
  
  vim.system(
    { "jing", "-c", schema, file },
    { text = true },
    function(result)
      vim.schedule(function()
        if result.code == 0 then
          vim.diagnostic.set(ns, bufnr, {})
        else
          local diagnostics = parse_jing_output(result.stdout)
          vim.diagnostic.set(ns, bufnr, diagnostics)
        end
      end)
    end
  )
end

function M.setup()
  vim.api.nvim_create_autocmd("BufEnter", {
    pattern = "*.xml",
    once = true,
    callback = parse_schemas_xml,
  })
  
  vim.api.nvim_create_autocmd("BufWritePost", {
    pattern = "*.xml",
    callback = function(ev) validate(ev.buf) end,
  })
  
  vim.api.nvim_create_user_command("JingValidate", function() validate(0) end, {})
  vim.api.nvim_create_user_command("JingToggle", function()
    enabled = not enabled
    vim.notify("Jing: " .. (enabled and "enabled" or "disabled"))
  end, {})
end

return M
