local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Dialog = Foundation.Dialog
local ButtonVariant = Foundation.Enums.ButtonVariant
local Orientation = Foundation.Enums.Orientation
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot
local useDefaultFocusBehavior = ReactFocusNavigation.useDefaultFocusBehavior

local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppPlayButtonPrivatePT = SharedFlags.FFlagLuaAppPlayButtonPrivatePT
local FFlagAppBloxConfirmationDialogBackCloses = SharedFlags.FFlagAppBloxConfirmationDialogBackCloses
local FFlagSplitPaneUnsavedDialogAlertStyle = SharedFlags.FFlagSplitPaneUnsavedDialogAlertStyle
local FFlagAppBloxConfirmationDialogConfirmVariant = SharedFlags.FFlagAppBloxConfirmationDialogConfirmVariant

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local FFlagEnableSplitPane = require(parent.SharedFlags).FFlagEnableSplitPane

local function ConfirmationDialog(props)
	local localization = useLocalization({
		confirmButtonText = "CommonUI.Controls.Action.Confirm",
		cancelButtonText = "CommonUI.Controls.Action.Cancel",
	})

	local fn = if FFlagAppBloxConfirmationDialogBackCloses then props.onClose or props.onCancel else props.onCancel
	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					fn()
					object:cancel()
				end),
			},
		}
	end, { fn })

	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		shouldRestoreFocus = false,

		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})
	local ref, ref2 = useDefaultFocusBehavior(focusRoot)

	local v
	if FFlagLuaAppPlayButtonPrivatePT then
		local v2 = {
			variant = if FFlagAppBloxConfirmationDialogConfirmVariant and props.confirmButtonVariant
				then props.confirmButtonVariant
				else ButtonVariant.Emphasis,
			text = props.confirmButtonText or localization.confirmButtonText,
			onActivated = props.onConfirm,
			ref = ref,
		}
		local v3 = {
			variant = if FFlagSplitPaneUnsavedDialogAlertStyle and props.cancelButtonVariant
				then props.cancelButtonVariant
				else ButtonVariant.Standard,
			text = props.cancelButtonText or localization.cancelButtonText,
			onActivated = props.onCancel,

			ref = if props.hideConfirmButton then ref else nil,
		}

		v = if props.hideConfirmButton then { v3 } else { v2, v3 }
	end

	local createElement = React.createElement
	local root = Dialog.Root
	local props2 = {
		hasBackdrop = not FFlagEnableSplitPane or props.hasBackdrop == nil or props.hasBackdrop,
		disablePortal = props.disablePortal,
		size = if FFlagLuaAppPlayButtonPrivatePT then props.size else nil,
		ref = ref2,
		onClose = if (FFlagEnableSplitPane or FFlagAppBloxConfirmationDialogBackCloses) and props.onClose ~= nil
			then props.onClose
			elseif props.showCloseButton then props.onCancel
			else nil,
	}

	local dialogTitle = React.createElement(Dialog.Title, { text = props.title })
	local dialogContent = React.createElement(Dialog.Content, nil, {
		DialogText = React.createElement(Dialog.Text, { Text = props.body }),
	})
	local reactCreateElement = React.createElement
	local actions = Dialog.Actions
	local vertical
	if FFlagLuaAppPlayButtonPrivatePT and props.orientButtonsVertically then
		vertical = Orientation.Vertical
	end
	local actions2

	if FFlagLuaAppPlayButtonPrivatePT then
		actions2 = v
	else
		actions2 = {
			{
				variant = if FFlagAppBloxConfirmationDialogConfirmVariant and props.confirmButtonVariant
					then props.confirmButtonVariant
					else ButtonVariant.Emphasis,
				text = props.confirmButtonText or localization.confirmButtonText,
				onActivated = props.onConfirm,
				ref = ref,
			},
			{
				variant = if FFlagSplitPaneUnsavedDialogAlertStyle and props.cancelButtonVariant
					then props.cancelButtonVariant
					else ButtonVariant.Standard,
				text = props.cancelButtonText or localization.cancelButtonText,
				onActivated = props.onCancel,
			},
		}
	end

	local props3 = {
		orientation = vertical,
		actions = actions2,
	}
	local children = {
		DialogTitle = dialogTitle,
		DialogContent = dialogContent,
		DialogActions = reactCreateElement(actions, props3),
	}
	return createElement(root, props2, children)
end

return ConfirmationDialog