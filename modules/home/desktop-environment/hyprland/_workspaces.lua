local function sortedMonitors()
local mons = {}
for _, m in ipairs(hl.get_monitors() or {}) do mons[#mons + 1] = m end
table.sort(mons, function(a, b) return a.name < b.name end)
return mons
end

function _G.wsOffset(mon)
mon = mon or hl.get_active_monitor()
if not mon then return 0 end
for i, m in ipairs(sortedMonitors()) do
    if m.name == mon.name then return (i - 1) * 10 end
end
return 0
end

function _G.wsTarget(base)
return base + _G.wsOffset()
end

-- for Quickshell: { "DP-1": 0, "HDMI-A-1": 10, ... }
function _G.wsOffsetsJson()
local parts = {}
for i, m in ipairs(sortedMonitors()) do
    parts[#parts + 1] = string.format("%q:%d", m.name, (i - 1) * 10)
end
return "{" .. table.concat(parts, ",") .. "}"
end

-- Workspace rules: new workspaces are always created on their own monitor
local function applyWorkspaceRules()
for i, m in ipairs(sortedMonitors()) do
    local off = (i - 1) * 10
    for n = 1, 5 do
    hl.workspace_rule({
        workspace = tostring(off + n),
        monitor = m.name,
        default = (n == 1),
    })
    end
end
end

function _G.focusWs(base)
local mon = hl.get_active_monitor()
if not mon then return end
local id = base + _G.wsOffset(mon)

local ws = hl.get_workspace(id)
local owner = ws and ws.monitor
if owner and owner.name ~= mon.name then
    local wasVisible = owner.active_workspace and owner.active_workspace.id == id
    hl.dispatch(hl.dsp.workspace.move({ workspace = id, monitor = mon.name }))
    if wasVisible then
    hl.dispatch(hl.dsp.focus({ monitor = owner.name }))
    hl.dispatch(hl.dsp.focus({ workspace = _G.wsOffset(owner) + 1 }))
    hl.dispatch(hl.dsp.focus({ monitor = mon.name }))
    end
end

hl.dispatch(hl.dsp.focus({ workspace = id }))
end

local function normalizeMonitors()
local active = hl.get_active_monitor()
for _, m in ipairs(sortedMonitors()) do
    local off = _G.wsOffset(m)
    local cur = m.active_workspace and m.active_workspace.id or -1
    if cur <= off or cur > off + 10 then
    hl.dispatch(hl.dsp.focus({ monitor = m.name }))
    _G.focusWs(1)
    end
end
if active then hl.dispatch(hl.dsp.focus({ monitor = active.name })) end
end

function _G.initMonitorWorkspaces()
applyWorkspaceRules()
normalizeMonitors()
end

pcall(hl.on, "monitor.added",   function() _G.initMonitorWorkspaces() end)
pcall(hl.on, "monitor.removed", function() _G.initMonitorWorkspaces() end)
