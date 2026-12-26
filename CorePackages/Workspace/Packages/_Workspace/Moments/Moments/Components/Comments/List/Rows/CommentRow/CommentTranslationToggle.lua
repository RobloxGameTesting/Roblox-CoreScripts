local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)

local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local useLocalization = Localization.Hooks.useLocalization

local options = {
	seeTranslation = "Feature.Moments.Action.CommentSeeTranslation",
	seeOriginal = "Feature.Moments.Action.CommentSeeOriginal",
}

local function nonEmpty(kind: string?): string? -- 2 equivalent calls inferred from this helper
	return if kind ~= nil and kind ~= "" then kind else nil
end

local function CommentTranslationToggle(props)
	local localization = useLocalization(options)
	local text
	if props.isShowingTranslation then
		text = nonEmpty(localization.seeOriginal) or "See original" -- inferred equivalent call
	else
		text = nonEmpty(localization.seeTranslation) or "See translation" -- inferred equivalent call
	end
	local onToggle = props.onToggle
	local commentId = props.commentId
	local onActivated = React.useCallback(function()
		onToggle(commentId)
	end, { onToggle, commentId })

	return React.createElement(Foundation.Button, {
		text = text,
		size = InputSize.XSmall,
		variant = ButtonVariant.Utility,
		onActivated = onActivated,
		LayoutOrder = props.LayoutOrder,
		testId = `moments-comment-translation-toggle-{commentId}`,
	})
end

return React.memo(CommentTranslationToggle)