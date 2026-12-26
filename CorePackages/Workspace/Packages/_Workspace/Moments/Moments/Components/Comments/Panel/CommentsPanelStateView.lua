local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local FoundationCloudAssets = require(parent.FoundationCloudAssets)
local Localization = require(parent.Localization)
local React = require(parent.React)

local CommentsListSkeletonView = require(Moments.Components.Comments.List.CommentsListSkeletonView)

local useLocalization = Localization.Hooks.useLocalization

local Button = Foundation.Button
local Empty = Foundation.Empty
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local options = {
	empty = "Feature.Moments.Label.NoCommentsYet",
	emptyInvite = "Feature.Moments.Label.FirstCommentInvite",
	disabled = "Feature.Moments.Label.CommentsDisabled",
	unavailable = "Feature.Moments.Label.CommentsUnavailable",
	retry = "Feature.Moments.Action.Retry",
}

FoundationCloudAssets.preloadAsset("pictograms/chat")

local function CommentsPanelStateView(props)
	local localization = useLocalization(options)

	if props.state == "loading" then
		return React.createElement(CommentsListSkeletonView, {
			testId = `moments-comments-state-{props.state}`,
		})
	elseif props.state == "empty" then
		return React.createElement(Empty, {
			icon = {
				name = "pictograms/chat",
				size = IconSize.XXLarge,
			},
			text = if props.isReadOnly then localization.empty else localization.emptyInvite,
			testId = `moments-comments-state-{props.state}`,
		})
	end

	return React.createElement(View, {
		tag = "col gap-medium size-full-0 auto-y",
		testId = `moments-comments-state-{props.state}`,
	}, {
		Message = React.createElement(Text, {
			Text = localization[props.state],
			tag = "auto-xy text-body-medium content-emphasis",
		}),
		Retry = if props.onRetry ~= nil
			then React.createElement(Button, {
				text = localization.retry,
				onActivated = props.onRetry,
				size = InputSize.Small,
				variant = ButtonVariant.Standard,
			})
			else nil,
	})
end

return CommentsPanelStateView