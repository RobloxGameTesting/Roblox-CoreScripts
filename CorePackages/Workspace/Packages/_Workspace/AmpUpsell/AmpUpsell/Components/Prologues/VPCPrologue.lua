local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Foundation = require(parent.Foundation)
local ButtonVariant = Foundation.Enums.ButtonVariant
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local Orientation = Foundation.Enums.Orientation

local LocalizationStrings = require(AmpUpsell.Common.LocalizationStrings)
local vpcPrologueStrings = LocalizationStrings.vpcPrologueStrings
local Types = require(AmpUpsell.Common.Types)

local GetFFlagEnableReusableVPCPrologue = require(AmpUpsell.Flags.GetFFlagEnableReusableVPCPrologue)

local function getBodyLocalizationKey(recourseData) -- 2 equivalent calls inferred from this helper
	if recourseData then
		if recourseData.enablePurchases == true then
			return vpcPrologueStrings.bodyPurchases
		elseif recourseData.contentAgeRestriction ~= nil then
			return vpcPrologueStrings.bodyContentRestriction
		elseif recourseData.friendManagementAction == "Unblock" then
			return vpcPrologueStrings.bodyUnblock
		end
	end
	return vpcPrologueStrings.bodyGeneric
end

local function ConfigurableVPCPrologue(props)
	local config = props.config or {}
	local localization = useLocalization({
		title = vpcPrologueStrings.title,
		body = getBodyLocalizationKey(props.recourseData), -- inferred equivalent call
		buttonAsk = vpcPrologueStrings.buttonAsk,
		buttonCancel = vpcPrologueStrings.buttonCancel,
	})

	local actions = {
		{
			text = config.confirmText or localization.buttonAsk,
			variant = ButtonVariant.Emphasis,
			onActivated = props.onConfirm,
		},
	}
	if not config.hideCancel then
		table.insert(actions, if config.cancelFirst then 1 else 2, {
			text = config.cancelText or localization.buttonCancel,
			variant = ButtonVariant.Standard,
			onActivated = props.onCancel,
		})
	end

	local flag = not config.omitLayoutOrder

	return React.createElement(Dialog.Root, {
		size = if config.dialogSize == "Medium" then DialogSize.Medium else DialogSize.Small,
		hasBackdrop = config.hasBackdrop,
		closeOnClickOutside = config.closeOnClickOutside,
		onClose = if config.onClose then config.onClose elseif config.onCloseCancels then props.onCancel else nil,
	}, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = if flag then 1 else nil,
			text = config.titleText or localization.title,
		}),
		Content = React.createElement(Dialog.Content, {
			LayoutOrder = if flag then 2 else nil,
		}, {
			Text = config.bodyContent or React.createElement(Dialog.Text, {
				Text = config.bodyText or localization.body,
			}),
		}),
		Buttons = React.createElement(Dialog.Actions, {
			LayoutOrder = if flag then 3 else nil,
			orientation = if config.actionOrientation == "Vertical"
				then Orientation.Vertical
				elseif config.actionOrientation == "Horizontal" then Orientation.Horizontal
				else nil,

			actions = actions,
		}),
	})
end

local function LegacyVPCPrologue(props)
	local bodyLocalizationKey = getBodyLocalizationKey(props.recourseData) -- inferred equivalent call
	local localization = useLocalization({
		title = vpcPrologueStrings.title,
		body = bodyLocalizationKey,
		buttonAsk = vpcPrologueStrings.buttonAsk,
		buttonCancel = vpcPrologueStrings.buttonCancel,
	})

	return React.createElement(Dialog.Root, { size = DialogSize.Small }, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = localization.title,
		}),
		Content = React.createElement(Dialog.Content, { LayoutOrder = 2 }, {
			Text = React.createElement(Dialog.Text, { Text = localization.body }),
		}),
		Buttons = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.buttonAsk,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onConfirm,
				},
				{
					text = localization.buttonCancel,
					variant = ButtonVariant.Standard,
					onActivated = props.onCancel,
				},
			},
		}),
	})
end

local function VPCPrologue(props)
	return React.createElement(
		if GetFFlagEnableReusableVPCPrologue() then ConfigurableVPCPrologue else LegacyVPCPrologue,
		props
	)
end

return VPCPrologue