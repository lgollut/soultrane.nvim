local M = {}

-- Align a run of entries without changing the order or contents of unknown lines.
local function append_entries(result, lines)
  local entries = {}
  local project_width, whole_width, fraction_width = 0, 0, 0

  for i, line in ipairs(lines) do
    local prefix, project, time, description = line:match '^([=?]?)%s*(%S+)%s+(%S+)%s+(.*)$'
    if project then
      if prefix ~= '' then
        project = prefix .. ' ' .. project
      end
      local whole, fraction = time:match '^(%d+)(%.%d+)$'
      whole, fraction = whole or time, fraction or ''
      entries[i] = { project = project, whole = whole, fraction = fraction, description = description }
      project_width = math.max(project_width, #project)
      whole_width = math.max(whole_width, #whole)
      fraction_width = math.max(fraction_width, #fraction)
    end
  end

  for i, line in ipairs(lines) do
    local entry = entries[i]
    if entry then
      local project_padding = string.rep(' ', project_width - #entry.project + 1)
      local time_padding = string.rep(' ', whole_width - #entry.whole)
      local description_padding = string.rep(' ', fraction_width - #entry.fraction + 1)
      line = entry.project .. project_padding .. time_padding .. entry.whole .. entry.fraction .. description_padding .. entry.description
    end
    table.insert(result, line)
  end
end

function M.format_lines(lines)
  local result, entries = {}, {}
  local function flush()
    if #entries > 0 then
      append_entries(result, entries)
      entries = {}
      table.insert(result, '')
    end
  end

  for _, line in ipairs(lines) do
    if line:match '^%d+/%d+/%d+' then
      flush()
      if #result > 0 and result[#result] ~= '' then
        table.insert(result, '')
      end
      table.insert(result, line)
      table.insert(result, '')
    elseif line:match '^%s*#' then
      flush()
      table.insert(result, line)
    elseif line:match '%S' then
      table.insert(entries, line)
    end
  end
  flush()
  return result
end

return M
