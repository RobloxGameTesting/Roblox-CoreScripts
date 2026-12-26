local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local useCreationFlowStrings = require(MomentsCreation.Hooks.useCreationFlowStrings)

local Dialog = Foundation.Dialog

local useFocusRoot = FocusNavigationUtils.useFocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useDefaultFocusBehavior = ReactFocusNavigation.useDefaultFocusBehavior

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function ReframeDiscardDialog(props)
	local creationFlowStrings = useCreationFlowStrings()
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
	local props2 = {
		LayoutOrder = 3,
		orientation = Foundation.Enums.Orientation.Vertical,
		actions = {
			{
				text = creationFlowStrings.GeneralCtaLeave,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
				onActivated = props.onConfirm,
			},
			{
				text = creationFlowStrings.GeneralCtaCancel,
				variant = Foundation.Enums.ButtonVariant.Standard,
				onActivated = onCancel,
				ref = ref,
			},
		},
	}
	return React.createElement(Dialog.Root, {
		ref = ref2,
		size = Foundation.Enums.DialogSize.Small,
		hasBackdrop = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = creationFlowStrings.ReframeDiscardTitle,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogText = React.createElement(Dialog.Text, {
					Text = creationFlowStrings.ReframeDiscardBody,
				}),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, props2),
	})
end

return ReframeDiscardDialog