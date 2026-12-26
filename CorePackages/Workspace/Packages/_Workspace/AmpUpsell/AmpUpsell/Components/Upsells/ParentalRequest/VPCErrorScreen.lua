local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local vpcErrorScreenStrings = require(AmpUpsell.Common.LocalizationStrings).vpcErrorScreenStrings

local getRetryBehaviorFromErrorCodeAndRetryNum = require(AmpUpsell.Common.VPCErrorUtils).getRetryBehaviorFromErrorCodeAndRetryNum
local getStringsFromErrorCodeAndRetryNum = require(AmpUpsell.Common.VPCErrorUtils).getStringsFromErrorCodeAndRetryNum
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local UIBlox = require(parent.UIBlox)
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Cryo = require(parent.Cryo)
local Enums = require(AmpUpsell.Common.Enums)
local VPCRetryBehaviorEnum = Enums.VPCRetryBehaviorEnum

local GetFFlagEnableVPCUpsellFoundationDialogHardening = require(AmpUpsell.Flags.GetFFlagEnableVPCUpsellFoundationDialogHardening)
local GetShouldUseFoundationUIVPCUpsell = require(AmpUpsell.Flags.GetShouldUseFoundationUIVPCUpsell)

local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant

local function selectScreenSize(p)
	return p.ScreenSize
end

local function VPCErrorScreen(props)
	local errorCode = props.errorCode
	local onRetryAmp = props.onRetryAmp
	local onRetryVPC = props.onRetryVPC
	local onCancel = props.onCancel
	local onSuccess = props.onSuccess
	local retryNum = props.retryNum
	local screenSize = useSelector(selectScreenSize)
	local disablePortal = if props.disablePortal then props.disablePortal else false
	local isInExperienceEntry = if props.isInExperienceEntry then props.isInExperienceEntry else false
	local shouldUseFoundationUIVPCUpsell = GetShouldUseFoundationUIVPCUpsell(isInExperienceEntry)

	local retryBehavior = getRetryBehaviorFromErrorCodeAndRetryNum(errorCode, retryNum)
	local strings = getStringsFromErrorCodeAndRetryNum(errorCode, retryNum)

	local localization = useLocalization(Cryo.Dictionary.join(vpcErrorScreenStrings, {
		titleText = strings.title,
		bodyText = strings.body,
	}))

	local buttons = {}
	local actions = {}
	if retryBehavior == VPCRetryBehaviorEnum.RetryVPC or retryBehavior == VPCRetryBehaviorEnum.RetryAMP then
		local onActivated = if retryBehavior == VPCRetryBehaviorEnum.RetryVPC then onRetryVPC else onRetryAmp

		if shouldUseFoundationUIVPCUpsell then
			actions = {
				{
					text = localization.cancelButton,
					variant = ButtonVariant.Standard,
					onActivated = onCancel,
				},
				{
					text = localization.retryButton,
					variant = ButtonVariant.Emphasis,
					onActivated = onActivated,
				},
			}
		else
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = onCancel,
						text = localization.cancelButton,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onActivated,
						text = localization.retryButton,
					},
				},
			}
		end
	elseif retryBehavior == VPCRetryBehaviorEnum.Success then
		if shouldUseFoundationUIVPCUpsell then
			actions = {
				{
					text = localization.okButton,
					variant = ButtonVariant.Standard,
					onActivated = onSuccess,
				},
			}
		else
			buttons = {
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onSuccess,
						text = localization.okButton,
					},
				},
			}
		end
	elseif shouldUseFoundationUIVPCUpsell then
		actions = {
			{
				text = localization.okButton,
				variant = ButtonVariant.Standard,
				onActivated = onCancel,
			},
		}
	else
		buttons = {
			{
				buttonType = ButtonType.PrimarySystem,
				props = {
					onActivated = onCancel,
					text = localization.okButton,
				},
			},
		}
	end

	if shouldUseFoundationUIVPCUpsell then
		return React.createElement(Dialog.Root, {
			size = DialogSize.Small,
			onClose = props.onClose or onCancel,
			disablePortal = disablePortal,
			hasBackdrop = if GetFFlagEnableVPCUpsellFoundationDialogHardening() then true else false,
		}, {
			DialogTitle = React.createElement(Dialog.Title, { text = localization.titleText }),
			DialogContent = React.createElement(
				Dialog.Content,
				{ LayoutOrder = 2 },
				{
					DialogText = React.createElement(Dialog.Text, { Text = localization.bodyText }),
				}
			),
			DialogActions = React.createElement(Dialog.Actions, {
				LayoutOrder = 3,
				actions = actions,
			}),
		})
	end
	return React.createElement(InteractiveAlert, {
		anchorPoint = Vector2.new(0.5, 0.5),
		position = UDim2.new(0.5, 0, 0.5, 0),
		screenSize = screenSize,
		title = localization.titleText,
		bodyText = localization.bodyText,
		buttonStackInfo = { buttons = buttons },
	})
end

return VPCErrorScreen