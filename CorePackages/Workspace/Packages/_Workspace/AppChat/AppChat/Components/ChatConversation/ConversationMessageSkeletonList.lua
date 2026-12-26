local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Skeleton = Foundation.Skeleton
local Radius = Foundation.Enums.Radius
local useTokens = Foundation.Hooks.useTokens

local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)

local itemList = {
	{ heightFactor = 1, isIncoming = true, showAvatarCircle = true, widthPercentage = 0.5, addBottomPadding = true },
	{ heightFactor = 1, isIncoming = true, showAvatarCircle = false, widthPercentage = 0.2 },
	{ heightFactor = 1, isIncoming = false, showAvatarCircle = false, widthPercentage = 0.6, addBottomPadding = true },
	{ heightFactor = 2, isIncoming = true, showAvatarCircle = true, widthPercentage = 0.75, addBottomPadding = true },
	{ heightFactor = 2, isIncoming = false, showAvatarCircle = false, widthPercentage = 0.75, addBottomPadding = true },
	{ heightFactor = 1, isIncoming = false, showAvatarCircle = false, widthPercentage = 0.4 },
	{ heightFactor = 1, isIncoming = true, showAvatarCircle = true, widthPercentage = 0.7, addBottomPadding = true },
	{
		heightFactor = 1,
		isIncoming = true,
		showAvatarCircle = false,
		widthPercentage = 0.5,
	},
}

local v = {
	size = UDim2.fromScale(1, 1),
	itemList = itemList,
}

local function renderSkeletonRow(props, tokens, chatPagePadding, layoutOrder: number)
	local yOffset = props.heightFactor * tokens.Size.Size_500 + tokens.Size.Size_400
	local size_900 = tokens.Size.Size_900
	local size_ = if props.addBottomPadding then tokens.Size.Size_600 else tokens.Size.Size_100

	return React.createElement(View, {
		testId = "ConversationMessageSkeletonRow",
		LayoutOrder = layoutOrder,
		tag = {
			["row align-y-bottom gap-small size-full-0 auto-y"] = true,
			["align-x-left"] = props.isIncoming,
			["align-x-right"] = not props.isIncoming,
		},
		padding = {
			left = UDim.new(0, chatPagePadding.left),
			right = UDim.new(0, chatPagePadding.right),
			bottom = UDim.new(0, size_),
			top = if props.addTopPadding then UDim.new(0, tokens.Size.Size_600) else nil,
		},
	}, {
		Avatar = if props.isIncoming and props.showAvatarCircle
			then React.createElement(Skeleton, {
				LayoutOrder = 1,
				radius = Radius.Circle,
				Size = UDim2.fromOffset(size_900, size_900),
			})
			else nil,

		Bubble = React.createElement(Skeleton, {
			LayoutOrder = 2,
			radius = Radius.Medium,
			Size = UDim2.new(props.widthPercentage, 0, 0, yOffset),
		}),
	})
end

local function ConversationMessageSkeletonList(p)
	local union = Cryo.Dictionary.union(v, p)
	local tokens = useTokens()
	local chatPagePadding = useChatPagePadding()

	local skeletonRows = {}
	for k, item in union.itemList or itemList do
		skeletonRows["SkeletonRow" .. k] = renderSkeletonRow(item, tokens, chatPagePadding, k)
	end

	return React.createElement(View, {
		testId = "ConversationMessageSkeletonList",
		Size = union.size,
		LayoutOrder = union.layoutOrder,
		tag = "size-full clip",
		layout = {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
		},
	}, skeletonRows)
end

return memo(ConversationMessageSkeletonList)