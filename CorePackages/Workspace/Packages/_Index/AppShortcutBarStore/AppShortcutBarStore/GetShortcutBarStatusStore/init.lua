local AppShortcutBarStore = script:FindFirstAncestor("AppShortcutBarStore")
local parent = AppShortcutBarStore.Parent

local Signals = require(parent.Signals)
local createShortcutBarStatusStore = require(script.createShortcutBarStatusStore)

return Signals.createComputed(createShortcutBarStatusStore)