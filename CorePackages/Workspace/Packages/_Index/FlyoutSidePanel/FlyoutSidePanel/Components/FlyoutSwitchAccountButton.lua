local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local ButtonSize = Foundation.Enums.ButtonSize
local InputSize = Foundation.Enums.InputSize

local FlyoutAccountSwitcherIXP = require(parent.SharedExperimentDefinition).FlyoutAccountSwitcherIXP

local SharedFlags = require(parent.SharedFlags)
local FFlagCTAChangeMorePageFlyoutButtonText = SharedFlags.FFlagCTAChangeMorePageFlyoutButtonText
local FFlagFlyoutMediumBottomActionButtons = SharedFlags.FFlagFlyoutMediumBottomActionButtons

local function FlyoutSwitchAccountButton(props)
	local onActivated = React.useCallback(
		function()
			if not FlyoutAccountSwitcherIXP.isUsernameAccountSwitcherEnabled() then
				props.closeDrawer()
			end
			if props.onSwitchAccountActivated then
				props.onSwitchAccountActivated()
			end
		end,
		{
			props.onSwitchAccountActivated,
			if not FlyoutAccountSwitcherIXP.isUsernameAccountSwitcherEnabled() then props.closeDrawer else nil,
		}
	)

	local localization = useLocalization({
		title = FFlagCTAChangeMorePageFlyoutButtonText
			and "Authentication.AccountSwitch.Header.SwitchAccountSentenceCase"
			or "Authentication.AccountSwitch.Action.SwitchAccount",
	})

	return React.createElement(Button, {
		testId = "--core-ui-flyout-button-switch-account",
		text = localization.title,
		variant = ButtonVariant.Standard,
		LayoutOrder = props.layoutOrder,
		onActivated = onActivated,
		isDisabled = false,
		size = if FFlagFlyoutMediumBottomActionButtons then InputSize.Medium else ButtonSize.Large,
		width = UDim.new(1, 0),
	})
end

return FlyoutSwitchAccountButton