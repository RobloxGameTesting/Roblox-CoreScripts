local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local CommentRowView = require(script.Parent.CommentRow.CommentRowView)

local useLocalization = Localization.Hooks.useLocalization

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize

local options = {
	retry = "Feature.Moments.Action.Retry",
	edit = "Feature.Moments.Action.Edit",
	sending = "Feature.Moments.Label.CommentSending",
	sendStatusUnknown = "Feature.Moments.Label.CommentSendStatusUnknown",
}

local function PendingCommentRowView(props)
	local localization = useLocalization(options)
	local v = if props.status == "Sending" then 0.5 else 0
	local groupTransparency, setGroupTransparency = React.useBinding(v)
	React.useEffect(function()
		setGroupTransparency(v)
	end, { v })

	local element
	if props.status == "OutcomeUnknown" and props.onEdit ~= nil then
		element = React.createElement(
			Foundation.View,
			{ tag = "row align-y-center gap-small auto-xy" },
			{
				Retry = if props.onRetry ~= nil
					then React.createElement(Foundation.Button, {
						LayoutOrder = 1,
						text = localization.retry,
						size = InputSize.XSmall,
						variant = ButtonVariant.Link,
						onActivated = props.onRetry,
						testId = `moments-comment-retry-{props.rowKey}`,
					})
					else nil,

				Edit = React.createElement(Foundation.Button, {
					LayoutOrder = 2,
					text = localization.edit,
					size = InputSize.XSmall,
					variant = ButtonVariant.Link,
					onActivated = props.onEdit,
					testId = `moments-comment-edit-{props.rowKey}`,
				}),
			}
		)
	end

	return React.createElement(CommentRowView, {
		LayoutOrder = props.LayoutOrder,
		commentId = props.rowKey,
		avatarUserId = nil,
		authorLabel = props.viewerUsername,
		isAuthorLoading = false,
		text = props.text,
		metadataLabel = if props.status == "Sending" then localization.sending else localization.sendStatusUnknown,
		avatarBackgroundStyle = props.avatarBackgroundStyle,
		GroupTransparency = groupTransparency,
		headerAction = if element ~= nil then element
			elseif props.status == "OutcomeUnknown" and props.onRetry ~= nil
			then React.createElement(Foundation.Button, {
				text = localization.retry,
				size = InputSize.XSmall,
				variant = ButtonVariant.Link,
				onActivated = props.onRetry,
				testId = `moments-comment-retry-{props.rowKey}`,
			})
			else nil,
	})
end

return PendingCommentRowView