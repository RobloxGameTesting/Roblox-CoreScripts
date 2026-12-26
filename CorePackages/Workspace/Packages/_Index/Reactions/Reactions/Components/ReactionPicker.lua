local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Constants = require(Reactions.Constants)
local ReactionButton = require(Reactions.Components.ReactionButton)
local ReactionSize = require(Reactions.Enums.ReactionSize)
local ReactionType = require(Reactions.Enums.ReactionType)

local Radius = Foundation.Enums.Radius
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function ReactionPicker(props)
	local tokens = useTokens()
	local reactions = props.reactions or Constants.PossibleReactions
	local testId = props.testId or "reaction-picker"
	local selectedReactions = props.selectedReactions
	local radius = props.radius or Radius.Circle

	local children = React.useMemo(
		function()
			local children = {}
			for layoutOrder, reactionType in reactions do
				children[reactionType] = React.createElement(ReactionButton, {
					reactionType = reactionType,
					isActive = selectedReactions ~= nil and selectedReactions[reactionType] == true,
					isHovered = props.hoveredReaction == reactionType,
					reactionSize = props.reactionSize,
					buttonRef = if props.getButtonRef then props.getButtonRef(reactionType) else nil,
					onActivated = function(vector2: Vector2)
						props.onReactionSelected(reactionType, vector2)
					end,
					entryDelay = (layoutOrder - 1) * 0.04,
					layoutOrder = layoutOrder,
					testId = `{testId}--{reactionType}`,
				})
			end
			return children
		end,
		{
			reactions,
			selectedReactions,
			props.hoveredReaction,
			props.reactionSize,
			props.getButtonRef,
			props.onReactionSelected,
			testId,
		}
	)

	return React.createElement(View, {
		tag = {
			["row gap-xxsmall auto-xy padding-small stroke-standard stroke-default"] = true,
			["radius-small"] = radius == Radius.Small,
			["radius-medium"] = radius == Radius.Medium,
			["radius-circle"] = radius == Radius.Circle,
		},
		backgroundStyle = props.backgroundStyle or tokens.Color.Surface.Surface_200,
		LayoutOrder = props.layoutOrder,
		testId = testId,
	}, children)
end

return ReactionPicker