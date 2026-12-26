local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useCallback = React.useCallback

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local BidirectionalFlatList = require(parent.VirtualizedList).BidirectionalFlatList

local PendingShimmerBubble = require(script.Parent.PendingShimmerBubble)

local v = {
	itemList = {
		{
			addBottomPadding = true,
			heightFactor = 1,
			isIncoming = true,
			showAvatarCircle = true,
			widthPercentage = 0.5,
		},
		{
			addBottomPadding = false,
			heightFactor = 1,
			isIncoming = true,
			showAvatarCircle = false,
			widthPercentage = 0.2,
		},

		{
			addBottomPadding = true,
			heightFactor = 1,
			isIncoming = false,
			showAvatarCircle = false,
			widthPercentage = 0.6,
		},

		{
			addBottomPadding = true,
			heightFactor = 2,
			isIncoming = true,
			showAvatarCircle = true,
			widthPercentage = 0.75,
		},

		{
			addBottomPadding = true,
			heightFactor = 2,
			isIncoming = false,
			showAvatarCircle = false,
			widthPercentage = 0.75,
		},
		{
			addBottomPadding = false,
			heightFactor = 1,
			isIncoming = false,
			showAvatarCircle = false,
			widthPercentage = 0.75,
		},
		{
			addBottomPadding = false,
			heightFactor = 1,
			isIncoming = false,
			showAvatarCircle = false,
			widthPercentage = 0.2,
		},

		{
			addBottomPadding = true,
			heightFactor = 2,
			isIncoming = true,
			showAvatarCircle = true,
			widthPercentage = 0.7,
		},
		{
			addBottomPadding = false,
			heightFactor = 1,
			isIncoming = true,
			showAvatarCircle = false,
			widthPercentage = 0.5,
		},
		{
			addTopPadding = true,
			addBottomPadding = false,
			heightFactor = 1,
			isIncoming = true,
			showAvatarCircle = false,
			widthPercentage = 0.2,
		},
	},

	size = UDim2.new(1, 0, 1, 0),
	minTransparency = 0.5,
	maxTransparency = 0.9,
}

local function PendingStateIndicator(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style
	local renderItem = useCallback(function(p)
		local len = math.max(1, #joined.itemList)

		local backgroundTransparency = joined.maxTransparency
			- (joined.maxTransparency - joined.minTransparency) * (p.index - 1) / len
		return React.createElement(
			PendingShimmerBubble,
			Cryo.Dictionary.join(p.item, { backgroundTransparency = backgroundTransparency })
		)
	end, { #joined.itemList })

	return React.createElement("Frame", {
		BackgroundColor3 = joinedStyle.Theme.BackgroundDefault.Color,
		BorderSizePixel = 0,
		Size = joined.size,
		Transparency = joinedStyle.Tokens.Color.None.Transparency,
		LayoutOrder = joined.layoutOrder,
	}, {
		ShimmerMessageList = React.createElement(BidirectionalFlatList, {
			data = joined.itemList,
			renderItem = renderItem,
			inverted = true,
			style = {
				BackgroundTransparency = 1,
				ScrollBarThickness = 0,
				Name = "ShimmerMessageList",
			},
			contentContainerStyle = { BackgroundTransparency = 1 },

			keyExtractor = function(_, p)
				return p
			end,
			optimizeInvertedCanvasResize = true,
		}),
	})
end

return memo(PendingStateIndicator)