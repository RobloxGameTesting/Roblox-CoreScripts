local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local ButtonVariant = Foundation.Enums.ButtonVariant
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local function RespawnDialog(props)
	local localization = useLocalization({
		heading = "Feature.AvatarSwitcher.Heading.RespawnToSwitch",
		respawnLaterMessage = "Feature.AvatarSwitcher.Label.RespawnLater",
		respawnNotAllowedMessage = "Feature.AvatarSwitcher.Message.RespawnNotAllowed",
		respawn = "Feature.AvatarSwitcher.Action.Respawn",
		respawnLater = "Feature.AvatarSwitcher.Action.RespawnLater",
		ok = "Feature.AvatarSwitcher.Action.OK",
	})

	local hasSavingChoice = props.savingChoice ~= nil

	local buttons
	if props.respawnEnabled then
		buttons = {
			{
				text = localization.respawn,
				variant = ButtonVariant.Emphasis,
				onActivated = props.onRespawn,
				isLoading = props.savingChoice == "Respawn",
				isDisabled = hasSavingChoice,
				testId = "avatar-workshop-respawn-button",
			},
			{
				text = localization.respawnLater,
				variant = ButtonVariant.Standard,
				onActivated = props.onDefer,
				isLoading = props.savingChoice == "Defer",
				isDisabled = hasSavingChoice,
				testId = "avatar-workshop-respawn-later-button",
			},
		}
	else
		buttons = {
			{
				text = localization.ok,
				variant = ButtonVariant.Emphasis,
				onActivated = props.onDefer,
				isLoading = hasSavingChoice,
				testId = "avatar-workshop-respawn-ok-button",
			},
		}
	end

	return React.createElement(Dialog.Root, {
		disablePortal = false,
		size = Foundation.Enums.DialogSize.Small,
		hasBackdrop = true,

		onClose = if hasSavingChoice then nil else props.onClose,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = localization.heading }),

		DialogContent = React.createElement(Dialog.Content, { LayoutOrder = 1 }, {
			DialogText = React.createElement(Dialog.Text, {
				Text = if props.respawnEnabled
					then localization.respawnLaterMessage
					else localization.respawnNotAllowedMessage,
			}),
		}),

		DialogActions = React.createElement(
			Foundation.View,
			{ tag = "col size-full-0 auto-y", LayoutOrder = 2, testId = "avatar-workshop-respawn-actions" },
			{
				Buttons = React.createElement(Foundation.ButtonGroup, {
					buttons = buttons,
					orientation = Foundation.Enums.Orientation.Vertical,
					fillBehavior = Foundation.Enums.FillBehavior.Fill,
				}),
			}
		),
	})
end

return RespawnDialog