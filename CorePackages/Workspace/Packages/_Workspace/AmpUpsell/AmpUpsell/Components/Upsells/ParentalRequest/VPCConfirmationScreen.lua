local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Cryo = require(parent.Cryo)

local GetFFlagEnableVPCUpsellFoundationDialogHardening = require(AmpUpsell.Flags.GetFFlagEnableVPCUpsellFoundationDialogHardening)
local GetShouldUseFoundationUIVPCUpsell = require(AmpUpsell.Flags.GetShouldUseFoundationUIVPCUpsell)

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local function selectScreenSize(p)
	return p.ScreenSize
end

local function VPCConfirmationScreen(props)
	local onAck = props.onAck
	local screenSize = useSelector(selectScreenSize)
	local messageStrings = props.messageStrings
	local parentEmails = props.parentEmails
	local disablePortal = if props.disablePortal then props.disablePortal else false
	local isInExperienceEntry = if props.isInExperienceEntry then props.isInExperienceEntry else false
	local shouldUseFoundationUIVPCUpsell = GetShouldUseFoundationUIVPCUpsell(isInExperienceEntry)

	local localization
	if #parentEmails == 1 then
		localization = useLocalization(Cryo.Dictionary.join(messageStrings, {
			bodyText = { messageStrings.oneParentBody, parentEmail = parentEmails[1] },
		}))
	else
		localization = useLocalization(Cryo.Dictionary.join(messageStrings, {
			bodyText = messageStrings.multipleParentsBody,
		}))
	end

	if shouldUseFoundationUIVPCUpsell then
		return React.createElement(Dialog.Root, {
			size = DialogSize.Small,
			onClose = props.onClose or onAck,
			disablePortal = disablePortal,
			hasBackdrop = if GetFFlagEnableVPCUpsellFoundationDialogHardening() then true else false,
		}, {
			DialogTitle = React.createElement(Dialog.Title, { text = localization.title }),
			DialogContent = React.createElement(
				Dialog.Content,
				{ LayoutOrder = 2 },
				{
					DialogText = React.createElement(Dialog.Text, { Text = localization.bodyText }),
				}
			),
			DialogActions = React.createElement(Dialog.Actions, {
				LayoutOrder = 3,
				actions = {
					{
						text = localization.buttonText,
						variant = ButtonVariant.Standard,
						onActivated = onAck,
					},
				},
			}),
		})
	end
	return React.createElement(InteractiveAlert, {
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.new(0.5, 0, 0.5, 0),
		screenSize = screenSize,
		title = localization.title,
		bodyText = localization.bodyText,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onAck,
						text = localization.buttonText,
					},
				},
			},
		},
	})
end

return VPCConfirmationScreen