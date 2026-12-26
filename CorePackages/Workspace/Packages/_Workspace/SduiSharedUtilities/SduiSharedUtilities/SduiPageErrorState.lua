local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)

local Foundation = require(parent.Foundation)
local SystemBanner = Foundation.SystemBanner
local AlertSeverity = Foundation.Enums.AlertSeverity
local ButtonVariant = Foundation.Enums.ButtonVariant
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local function SduiPageErrorState(props)
	local localization = useLocalization({
		title = "CommonUI.Messages.Response.PageError",
		description = "Feature.Toast.NetworkingError.SomethingIsWrong",
		retry = "InGame.CommonUI.Button.Retry",
	})
	return React.createElement(SystemBanner, {
		severity = AlertSeverity.Error,
		title = localization.title,
		description = localization.description,
		actions = {
			{
				text = localization.retry,
				variant = ButtonVariant.Standard,
				onActivated = props.refresh,
			},
		},
	})
end
return React.memo(SduiPageErrorState)