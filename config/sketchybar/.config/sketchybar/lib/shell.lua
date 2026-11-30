local M = {}

-- Quote a value so the shell reads it as one literal word.
function M.quote(value)
    return "'" .. (tostring(value):gsub("'", "'\\''")) .. "'"
end

-- sbar.exec with the output always a string: cb(output, ok, exit_code).
-- Never blocks the event loop.
function M.run(cmd, cb)
    sbar.exec(cmd, function(out, exit_code)
        cb(type(out) == "string" and out or tostring(out), exit_code == 0, exit_code)
    end)
end

return M
