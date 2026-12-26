local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local Screens = require(AvatarWorkshop.Navigation.Screens)
local useContinueAction = require(AvatarWorkshop.Hooks.useContinueAction)
local useNavigation = require(AvatarWorkshop.Hooks.useNavigation)
local ActionBar = require(script.Parent.ActionBar)
local FFlagAXAvatarWorkshopPinning = require(AvatarWorkshop.Flags.FFlagAXAvatarWorkshopPinning)
local PinAvatarContainer = require(AvatarWorkshop.Components.PinAvatar.PinAvatarContainer)

local function YourAvatarsActionBar()
	local navigation = useNavigation()
	local onActivated = useContinueAction()
	local localization = useLocalization({
		continue = "Feature.AvatarSwitcher.Action.Continue",
		editAvatar = "Feature.AvatarWorkshop.Action.EditAvatar",
	})

	local onActivated2 = React.useCallback(function()
		navigation.navigate(Screens.Workshop.Customize)
	end, { navigation })

	return React.createElement(ActionBar, {
		actions = {
			{
				key = "ContinueButton",
				text = localization.continue,
				onActivated = onActivated,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
				testId = "avatar-workshop-continue-button",
			},
			{
				key = "EditAvatarButton",
				text = localization.editAvatar,
				onActivated = onActivated2,
				variant = Foundation.Enums.ButtonVariant.Standard,
				testId = "avatar-workshop-edit-avatar-button",
			},
		},
		trailing = if FFlagAXAvatarWorkshopPinning then React.createElement(PinAvatarContainer) else nil,
	})
end

return YourAvatarsActionBar