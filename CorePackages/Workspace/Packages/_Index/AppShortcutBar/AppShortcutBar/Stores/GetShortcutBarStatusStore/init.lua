local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local Signals = require(parent.Signals)
local createShortcutBarStatusStore = require(script.createShortcutBarStatusStore)

local FFlagEnableStickyShortcutBarOnAllPlatforms = require(parent.SharedFlags).FFlagEnableStickyShortcutBarOnAllPlatforms

if FFlagEnableStickyShortcutBarOnAllPlatforms then
	return require(parent.AppShortcutBarStore).GetShortcutBarStatusStore
end

return Signals.createComputed(createShortcutBarStatusStore)