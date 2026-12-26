local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local Localization = require(parent.Localization)
local React = require(parent.React)

local useLocalization = Localization.Hooks.useLocalization

local EventNames = require(Package.Analytics.EventNames)
local MenuButton = require(Package.Components.Common.MenuButton)
local useAnalytics = require(Package.Analytics.useAnalytics)

local function ShowMoreButton(props)
	local analytics = useAnalytics()
	local localization = useLocalization({ showMore = "Feature.Avatar.Action.ShowMore" })

	local onActivated = React.useCallback(function()
		analytics.fireEvent(EventNames.CapturesShowMoreInGameMenu)
		props.onActivated()
	end, { props.onActivated })

	return React.createElement(MenuButton, {
		buttonHeight = props.buttonHeight,
		LayoutOrder = props.LayoutOrder,
		onActivated = onActivated,
		text = localization.showMore,
	})
end

return ShowMoreButton