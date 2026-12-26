local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local Dialog = Foundation.Dialog
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useLocalization = Localization.Hooks.useLocalization

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local options = {
	continue = "Feature.Moments.Action.Continue",
	cancel = "Feature.Moments.Action.Cancel",
	dialogTitle = "Feature.Moments.Title.EDPMomentIPReportInstructions",
	dialogBody = "Feature.Moments.Body.EDPMomentIPReportInstructions",
}

local function EdpVideoIpReportDialog(props)
	local localization = useLocalization(options)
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
	local ref = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	return React.createElement(Dialog.Root, {
		ref = ref,
		disablePortal = false,
		hasBackdrop = true,
		onClose = props.onCancel,
		size = Foundation.Enums.DialogSize.Medium,
		testId = "moments-edp-video-ip-report-dialog",
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = localization.dialogTitle,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogText = React.createElement(Dialog.Text, { Text = localization.dialogBody }),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.continue,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = props.onContinue,
					testId = "moments-edp-video-ip-report-continue",
				},
				{
					text = localization.cancel,
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = props.onCancel,
					testId = "moments-edp-video-ip-report-cancel",
				},
			},
		}),
	})
end

return EdpVideoIpReportDialog