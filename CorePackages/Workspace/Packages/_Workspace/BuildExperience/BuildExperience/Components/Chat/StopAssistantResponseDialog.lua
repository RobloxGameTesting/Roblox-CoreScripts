local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local Dialog = Foundation.Dialog
local ButtonVariant = Foundation.Enums.ButtonVariant
local DialogSize = Foundation.Enums.DialogSize
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useDefaultFocusBehavior = ReactFocusNavigation.useDefaultFocusBehavior

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function StopAssistantResponseDialog(props)
	local localization = useLocalization({
		cancel = LocalizationStrings.CHAT_STOP_CONFIRMATION_CANCEL,
		description = LocalizationStrings.CHAT_STOP_CONFIRMATION_DESCRIPTION,
		stop = LocalizationStrings.CHAT_STOP_CONFIRMATION_ACTION,
		title = LocalizationStrings.CHAT_STOP_CONFIRMATION_TITLE,
	})
	local onCancel = props.onCancel
	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onCancel()
					object:cancel()
				end),
			},
		}
	end, { onCancel })
	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		shouldRestoreFocus = false,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	local ref, ref2 = useDefaultFocusBehavior(focusRoot)

	local props2 = React.useMemo(function()
		return {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.stop,
					variant = ButtonVariant.Alert,
					onActivated = props.onConfirm,
				},
				{
					text = localization.cancel,
					variant = ButtonVariant.Standard,
					onActivated = onCancel,
					ref = ref,
				},
			},
		}
	end, { localization.cancel, localization.stop, onCancel, props.onConfirm, ref })

	return React.createElement(Dialog.Root, {
		ref = ref2,
		disablePortal = false,
		hasBackdrop = true,
		size = DialogSize.Small,
		testId = "stop-assistant-response-dialog",
	}, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = localization.title,
		}),
		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				Description = React.createElement(Dialog.Text, { Text = localization.description }),
			}
		),
		Actions = React.createElement(Dialog.Actions, props2),
	})
end

return StopAssistantResponseDialog