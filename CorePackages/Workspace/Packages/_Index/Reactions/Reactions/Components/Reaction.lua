local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Constants = require(Reactions.Constants)
local ReactionSize = require(Reactions.Enums.ReactionSize)
local ReactionType = require(Reactions.Enums.ReactionType)

local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens

local function getSizeToken(tokens, size) -- 1 equivalent call inferred from this helper
	if size == ReactionSize.XSmall then
		return tokens.Size.Size_500
	elseif size == ReactionSize.Small then
		return tokens.Size.Size_600
	elseif size == ReactionSize.Large then
		return tokens.Size.Size_1200
	end
	return tokens.Size.Size_800
end

local function Reaction(props)
	local tokens = useTokens()

	local image = if typeof(props.reactionType) == "string"
		then Constants.ReactionIconMappings[props.reactionType]
		else props.reactionType:map(function(key: string)
			return Constants.ReactionIconMappings[key] or ""
		end)

	local sizeToken = getSizeToken(tokens, props.size) -- inferred equivalent call

	return React.createElement(Image, {
		Image = image,
		Size = props.Size or UDim2.fromOffset(sizeToken, sizeToken),
		imageStyle = props.imageStyle,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position,
		Rotation = props.Rotation,
		scale = props.scale,
		AnchorPoint = props.AnchorPoint,
		ZIndex = props.ZIndex,
		testId = props.testId,
	})
end

return React.memo(Reaction)