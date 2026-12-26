local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local BuilderIcons = require(parent.BuilderIcons)

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableFlyoutUncheckedBadge = SharedFlags.FFlagEnableFlyoutUncheckedBadge

local function ChevronSmallDownButton(props)
	return React.createElement(Foundation.View, {
		tag = "position-center-right anchor-center-right auto-xy radius-circle bg-action-standard padding-xsmall",
		onActivated = props.onActivated,
		testId = "--core-ui-flyout-switch-account-chevron",
		LayoutOrder = if FFlagEnableFlyoutUncheckedBadge then props.layoutOrder else nil,
	}, {
		Icon = React.createElement(Foundation.Icon, {
			tag = "position-center-center anchor-center-center auto-xy content-emphasis",
			name = BuilderIcons.Icon.ChevronSmallDown,
			size = IconSize.Medium,
		}),
	})
end

return ChevronSmallDownButton