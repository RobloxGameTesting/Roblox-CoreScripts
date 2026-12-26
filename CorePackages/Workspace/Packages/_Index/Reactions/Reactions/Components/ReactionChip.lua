local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Reaction = require(Reactions.Components.Reaction)
local ReactionType = require(Reactions.Enums.ReactionType)
local abbreviateReactionCount = require(Reactions.Utils.abbreviateReactionCount)
local getTopReactions = require(Reactions.Utils.getTopReactions)

local Image = Foundation.Image
local Text = Foundation.Text
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens
local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local ThumbnailType = Foundation.Enums.ThumbnailType

local function ReactionChip(props)
	local tokens = useTokens()
	local testId = props.testId or "reaction-chip"

	local topReactions = React.useMemo(function()
		return getTopReactions(props.reactionCounts, 3)
	end, { props.reactionCounts })

	local result = React.useMemo(function()
		return {
			radius = UDim.new(0, tokens.Radius.Circle),
			offset = tokens.Size.Size_150,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens })

	if topReactions.totalCount <= 0 then
		return nil
	end

	local udim = UDim2.fromOffset(tokens.Size.Size_400, tokens.Size.Size_400)
	local hasUserIds = props.userIds ~= nil and #props.userIds > 0
	local children = {}

	for layoutOrder, reactionType in topReactions.reactions do
		children[reactionType] = React.createElement(Reaction, {
			reactionType = reactionType,
			Size = udim,
			LayoutOrder = layoutOrder,
			testId = `{testId}--reaction`,
		})
	end

	if hasUserIds then
		local userIds = props.userIds
		for i = 1, math.min(2, #userIds) do
			children[`Avatar{i}`] = React.createElement(Image, {
				Image = getRbxThumb(ThumbnailType.AvatarHeadShot, userIds[i], ThumbnailSize.Small),
				tag = "size-400-400 radius-circle bg-shift-300",
				LayoutOrder = i + 3,
				testId = `{testId}--avatar`,
			})
		end
	elseif topReactions.totalCount > 1 then
		local localizeCount = props.localizeCount or abbreviateReactionCount
		children.Count = React.createElement(Text, {
			Text = localizeCount(topReactions.totalCount),
			tag = "auto-xy text-label-medium content-emphasis",
			LayoutOrder = 4,
			testId = `{testId}--count`,
		})
	end

	return React.createElement(View, {
		tag = "size-0-800 auto-x padding-xxsmall radius-circle",
		backgroundStyle = props.borderStyle or tokens.Color.Surface.Surface_0,
		LayoutOrder = props.layoutOrder,
	}, {
		Chip = React.createElement(View, {
			tag = "row align-y-center gap-xsmall size-0-full auto-x padding-x-small radius-circle bg-surface-300",
			onActivated = props.onActivated,
			cursor = if props.onActivated then result else nil,
			testId = testId,
		}, children),
	})
end

return ReactionChip