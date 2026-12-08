local fn = require("utils.functions")
-- Flags
local locked           = { locked = true }
local mouse            = { mouse = true }
local release          = { release = true }
local repeating        = { repeating = true }
local locked_repeating = { locked = true, repeating = true }

local function normalise_keybind(key)
    return key:gsub("%s+", ""):lower()
end

local function valid_keybind(key)
    return type(key) == "string" and key:match("%S") ~= nil
end

local function repeating_unless_mouse(key)
    return not normalise_keybind(key):find("mouse", 1, true) and repeating or nil
end

local function flatten_keybinds(keybinds, keys)
    keys = keys or {}

    if type(keybinds) == "table" then
        for _, keybind in pairs(keybinds) do
            flatten_keybinds(keybind, keys)
        end
    elseif valid_keybind(keybinds) then
        keys[#keys + 1] = keybinds
    end

    return keys
end

local function create_bind(keybinds, action, description, flags)
    if type(description) ~= "string" then
        -- Allow to create_bind without description
        if flags == nil then
            flags = description
        end
        description = nil
    end
    local get_flags = type(flags) == "function" and flags or function()
        return flags
    end
    local desc_opts = description and {description = description} or nil

    for _, key in ipairs(flatten_keybinds(keybinds)) do
        local final_flags = fn.merge(get_flags(key), desc_opts)
        hl.bind(key, action, final_flags)
    end
end

local function extend_keybind(base, suffix)
    return valid_keybind(base) and base .. " + " .. suffix or nil
end

local function kiite(ipc_call)
    local str = string.gsub("kiite ipc $call", "%$(%w+)", {call= ipc_call})
    return hl.dsp.exec_cmd(str)
end

return {
    locked = locked,
    mouse = mouse,
    release = release,
    repeating = repeating,
    locked_repeating = locked_repeating,
    create_bind = create_bind,
    extend_keybind = extend_keybind,
    kiite = kiite,
    normalise_keybind = normalise_keybind,
}
