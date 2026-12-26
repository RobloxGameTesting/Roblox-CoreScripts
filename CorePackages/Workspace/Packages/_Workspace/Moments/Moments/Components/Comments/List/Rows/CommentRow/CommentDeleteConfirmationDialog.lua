local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local useLocalization = Localization.Hooks.useLocalization

local Dialog = Foundation.Dialog
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local options = {
	title = "Feature.Moments.Label.DeleteCommentTitle",
	body = "Feature.Moments.Label.DeleteCommentBody",
	delete = "Feature.Moments.Action.Delete",
	cancel = "Feature.Moments.Action.Cancel",
}

local function CommentDeleteConfirmationDialog(props)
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
		size = Foundation.Enums.DialogSize.Medium,
		hasBackdrop = true,
		testId = `moments-comment-delete-dialog-{props.commentId}`,
	}, {
		DialogTitle = React.createElement(Dialog.Title, {
			text = localization.title,
			LayoutOrder = 1,
		}),
		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				DialogText = React.createElement(Dialog.Text, { Text = localization.body }),
			}
		),
		DialogActions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = localization.delete,
					variant = Foundation.Enums.ButtonVariant.Emphasis,
					onActivated = props.onConfirm,
					testId = `moments-comment-delete-confirm-{props.commentId}`,
				},
				{
					text = localization.cancel,
					variant = Foundation.Enums.ButtonVariant.Standard,
					onActivated = props.onCancel,
					testId = `moments-comment-delete-cancel-{props.commentId}`,
				},
			},
		}),
	})
end

return CommentDeleteConfirmationDialog