local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local useContinueAction = require(AvatarWorkshop.Hooks.useContinueAction)
local ActionBar = require(script.Parent.ActionBar)
local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local PinAvatarContainer = require(AvatarWorkshop.Components.PinAvatar.PinAvatarContainer)

local function CustomizeActionBar()
	local onActivated = useContinueAction()
	local localization = useLocalization({ continue = "Feature.AvatarSwitcher.Action.Continue" })

	return React.createElement(ActionBar, {
		actions = {
			{
				key = "ContinueButton",
				text = localization.continue,
				onActivated = onActivated,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
				testId = "avatar-workshop-continue-button",
			},
		},
		trailing = if FFlagAXAvatarWorkshopPinning then React.createElement(PinAvatarContainer) else nil,
	})
end

return CustomizeActionBar