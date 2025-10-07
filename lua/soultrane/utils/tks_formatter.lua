local M = {}

function M.format_tks(content)
  local lines = {}
  for line in content:gmatch("[^\r\n]*") do
    table.insert(lines, line)
  end

  local result = {}
  local current_block = {}
  local current_date = nil
  local is_first_date = true
  
  -- Process lines and group by date blocks
  local i = 1
  while i <= #lines do
    local line = lines[i]
    
    -- Check if it's a date line
    if line:match("^%d+/%d+/%d+") then
      -- Process previous block if exists
      if current_date and #current_block > 0 then
        if not is_first_date then
          table.insert(result, "")  -- Empty line before date (not for first date)
        end
        table.insert(result, current_date)
        table.insert(result, "")  -- Empty line after date
        local formatted_block = M.format_block(current_block)
        for _, formatted_line in ipairs(formatted_block) do
          table.insert(result, formatted_line)
        end
        is_first_date = false
      end
      
      -- Start new block
      current_date = line
      current_block = {}
      
    -- Check if it's a comment line (starts with #)
    elseif line:match("^#") then
      -- Process current block if exists
      if current_date and #current_block > 0 then
        if not is_first_date then
          table.insert(result, "")  -- Empty line before date (not for first date)
        end
        table.insert(result, current_date)
        table.insert(result, "")  -- Empty line after date
        local formatted_block = M.format_block(current_block)
        for _, formatted_line in ipairs(formatted_block) do
          table.insert(result, formatted_line)
        end
        table.insert(result, "")  -- Empty line after block
        current_date = nil
        current_block = {}
        is_first_date = false
      end
      
      -- Add comment lines as-is
      table.insert(result, "")  -- Empty line before comments
      while i <= #lines and lines[i]:match("^#") do
        table.insert(result, lines[i])
        i = i + 1
      end
      i = i - 1  -- Adjust because we'll increment at the end
      
    -- Check if it's an empty line
    elseif line:match("^%s*$") then
      -- Skip empty lines, we'll add them where needed
      
    -- It's an entry line
    else
      table.insert(current_block, line)
    end
    
    i = i + 1
  end
  
  -- Process final block if exists
  if current_date and #current_block > 0 then
    if not is_first_date then
      table.insert(result, "")  -- Empty line before date (not for first date)
    end
    table.insert(result, current_date)
    table.insert(result, "")  -- Empty line after date
    local formatted_block = M.format_block(current_block)
    for _, formatted_line in ipairs(formatted_block) do
      table.insert(result, formatted_line)
    end
    table.insert(result, "")  -- Empty line after final block
  end
  
  return table.concat(result, "\n")
end

function M.format_block(block)
  if #block == 0 then return {} end
  
  local entries = {}
  local max_project_width = 0
  local max_time_before_dot = 0
  local max_time_after_dot = 0
  local has_decimal = false
  
  -- Parse entries and calculate max widths
  for _, line in ipairs(block) do
    local prefix = ""
    local content_line = line
    
    -- Check for prefixes: = (locked), ? (draft), or regular entry
    if line:match("^=") then
      prefix = "= "
      content_line = line:sub(2):gsub("^%s*", "")
    elseif line:match("^%?") then
      prefix = "? "
      content_line = line:sub(2):gsub("^%s*", "")
    else
      content_line = line:gsub("^%s*", "")
    end
    
    -- Parse: project_code time description
    local project, time, description = content_line:match("^(%S+)%s+(%S+)%s+(.*)")
    if project and time and description then
      table.insert(entries, {
        prefix = prefix,
        project = project,
        time = time,
        description = description
      })
      
      -- Update max widths (project width includes prefix length for alignment)
      local effective_project_width = #prefix + #project
      max_project_width = math.max(max_project_width, effective_project_width)
      
      -- Analyze time format for proper decimal alignment
      local before_dot, after_dot = time:match("^(%d+)%.(%d+)$")
      if before_dot and after_dot then
        has_decimal = true
        max_time_before_dot = math.max(max_time_before_dot, #before_dot)
        max_time_after_dot = math.max(max_time_after_dot, #after_dot)
      else
        -- It's an integer
        max_time_before_dot = math.max(max_time_before_dot, #time)
      end
    else
      -- If parsing fails, keep original line
      table.insert(entries, {
        original = line
      })
    end
  end
  
  -- Format entries with proper alignment
  local formatted = {}
  for _, entry in ipairs(entries) do
    if entry.original then
      -- Use original line if parsing failed
      table.insert(formatted, entry.original)
    else
      -- Format with alignment using manual padding
      local project_with_prefix = entry.prefix .. entry.project
      local project_padded = project_with_prefix .. string.rep(" ", max_project_width - #project_with_prefix)
      
      -- Format time with decimal alignment
      local time_padded
      if has_decimal then
        local before_dot, after_dot = entry.time:match("^(%d+)%.(%d+)$")
        if before_dot and after_dot then
          -- It's a decimal number
          local before_padded = string.rep(" ", max_time_before_dot - #before_dot) .. before_dot
          local after_padded = after_dot .. string.rep(" ", max_time_after_dot - #after_dot)
          time_padded = before_padded .. "." .. after_padded
        else
          -- It's an integer, align as if it had decimal
          local before_padded = string.rep(" ", max_time_before_dot - #entry.time) .. entry.time
          local after_padded = string.rep(" ", max_time_after_dot + 1)  -- +1 for the missing dot
          time_padded = before_padded .. after_padded
        end
      else
        -- No decimals in this block, just right-align
        time_padded = string.rep(" ", max_time_before_dot - #entry.time) .. entry.time
      end
      
      local formatted_line = project_padded .. " " .. time_padded .. " " .. entry.description
      table.insert(formatted, formatted_line)
    end
  end
  
  return formatted
end

return M 