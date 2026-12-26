local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent

local React = require(parent.React)
local Hooks = require(AppShortcutBar.Hooks)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local function AppShortcutBarStatusListener(p)
	local appShortcutBarHeight = Hooks.useAppShortcutBarHeight()

	local appPolicy = useAppPolicy(function(p)
		return p.getStickyShortcutBarEnabled()
	end)

	local shortcutBarVisible = Hooks.useShortcutBarVisible()

	local v = appPolicy and shortcutBarVisible
	React.useEffect(function()
		if p.onHeightChanged then
			local appShortcutBarHeight2 = if v then appShortcutBarHeight else 0
			p.onHeightChanged(appShortcutBarHeight2)
		end
	end, { v, appShortcutBarHeight, p.onHeightChanged })

	return nil
end

return AppShortcutBarStatusListener