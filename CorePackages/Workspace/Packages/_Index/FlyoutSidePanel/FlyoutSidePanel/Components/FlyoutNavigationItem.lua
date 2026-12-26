local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local FlyoutContentSettings = require(script.Parent.Parent.Config.FlyoutContentSettings)
local PrimaryNavigationItem = require(script.Parent.PrimaryNavigationItem)

local useFlyoutItemNavigation = require(script.Parent.Parent.Hooks.useFlyoutItemNavigation)

local function FlyoutNavigationItem(props)
	local onActivated = useFlyoutItemNavigation(props.item, props.closeDrawer, props.buildCreatorWebNavUrl)

	local localization = useLocalization({ text = props.item.textKey })

	return React.createElement(PrimaryNavigationItem, {
		layoutOrder = props.layoutOrder,
		onActivated = onActivated,
		icon = props.item.icon,
		text = localization.text,
		notificationCount = props.item.notificationCount,
		testId = props.item.itemType,
	})
end

return FlyoutNavigationItem