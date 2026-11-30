local constants = require("kube_yaml_schema.constants")
local state = require("kube_yaml_schema.state")

local M = {}

---@param ... string
---@return string
function M.path_join(...)
  return table.concat({ ... }, "/")
end

---@param value string?
---@return string
function M.sanitize_filename(value)
  return (value or ""):gsub("[^%w%._%-]", "_")
end

---@param level integer
---@param message string
---@return nil
function M.notify(level, message)
  if not state.opts.notify then
    return
  end

  vim.notify(message, level, { title = "kube-yaml-schema" })
end

---@param bufnr integer
---@return boolean
function M.is_yaml_filetype(bufnr)
  local filetype = vim.bo[bufnr].filetype
  return filetype == "yaml" or filetype:match("^yaml") ~= nil
end

---@param bufnr integer
---@return boolean
function M.is_common_non_kubernetes_file(bufnr)
  local path = vim.api.nvim_buf_get_name(bufnr):gsub("\\", "/")
  if path == "" then
    return false
  end

  for _, dir in ipairs(constants.non_kubernetes_dirs) do
    if path:find("/" .. dir .. "/", 1, true) then
      return true
    end
  end

  local stem = vim.fs.basename(path):lower():gsub("%.ya?ml$", ""):match("^%.?[^.]+")
  return constants.non_kubernetes_files[stem] == true
end

return M
