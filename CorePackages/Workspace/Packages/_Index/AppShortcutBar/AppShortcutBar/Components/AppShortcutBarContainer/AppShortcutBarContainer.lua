local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local ComponentsAppShortcutBar = require(AppShortcutBar.Components.AppShortcutBar)
local AppStickyShortcutBar = require(AppShortcutBar.Components.AppStickyShortcutBar)

local useAppShortcutBarProps = require(script.Parent.useAppShortcutBarProps)
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy

local FFlagEnableStickyShortcutBarOnAllPlatforms = require(parent.SharedFlags).FFlagEnableStickyShortcutBarOnAllPlatforms

function AppShortcutBarContainer(props)
	local appShortcutBarProps = useAppShortcutBarProps()

	local appPolicy = useAppPolicy(function(p)
		return p.getStickyShortcutBarEnabled()
	end)

	if appPolicy or FFlagEnableStickyShortcutBarOnAllPlatforms then
		return React.createElement(
			AppStickyShortcutBar,
			if FFlagEnableStickyShortcutBarOnAllPlatforms then Cryo.Dictionary.join(appShortcutBarProps, {
				isLeftNavVisible = props.isLeftNavVisible,
				currentPage = props.currentPage,
			}) else appShortcutBarProps
		)
	end

	return React.createElement(ComponentsAppShortcutBar, appShortcutBarProps)
end

return AppShortcutBarContainer