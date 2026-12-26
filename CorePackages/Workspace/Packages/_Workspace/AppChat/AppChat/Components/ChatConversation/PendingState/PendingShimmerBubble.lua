local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local useChatPagePadding = require(AppChat.Contexts.ChatPagePadding.useChatPagePadding)
local useStyle = UIBlox.Core.Style.useStyle

local v = {
	addTopPadding = false,
	addBottomPadding = false,
	backgroundTransparency = 0.4,
	heightFactor = 1,
	isIncoming = false,
	showAvatarCircle = false,
	widthPercentage = 0.5,
}

local function PendingShimmerBubble(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style

	local size_ = if joined.addBottomPadding then joinedStyle.Tokens.Size.Size_600 else joinedStyle.Tokens.Size.Size_100
	local size_900 = joinedStyle.Tokens.Size.Size_900
	local color = joinedStyle.Theme.UIDefault.Color
	local chatPagePadding = useChatPagePadding()

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment =
				if joined.isIncoming then Enum.HorizontalAlignment.Left else Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, joinedStyle.Tokens.Size.Size_100),
		}),
		ContentPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, chatPagePadding.left),
			PaddingRight = UDim.new(0, chatPagePadding.right),
			PaddingBottom = UDim.new(0, size_),
			PaddingTop = if joined.addTopPadding then UDim.new(0, joinedStyle.Tokens.Size.Size_600) else nil,
		}),
		IncomingFrame = if joined.isIncoming
			then React.createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Size = UDim2.new(0, size_900, 0, size_900),
					LayoutOrder = 1,
				},
				{
					AvatarCircleShimmer = if joined.showAvatarCircle
						then React.createElement(
							"Frame",
							{
								BackgroundTransparency = joined.backgroundTransparency,
								BackgroundColor3 = color,
								BorderSizePixel = 0,
								Size = UDim2.new(1, 0, 1, 0),
								LayoutOrder = 1,
							},
							{
								UICorner = React.createElement("UICorner", {
									CornerRadius = UDim.new(1, joinedStyle.Tokens.Radius.Circle),
								}),
							}
						)
						else nil,
				}
			)
			else nil,

		ShimmerBubble = React.createElement(
			"Frame",
			{
				BackgroundTransparency = joined.backgroundTransparency,
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				Size = UDim2.new(
					joined.widthPercentage,
					0,
					0,
					joined.heightFactor * joinedStyle.Tokens.Size.Size_500 + joinedStyle.Tokens.Size.Size_400
				),
				LayoutOrder = 2,
			},
			{
				UICorner = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, joinedStyle.Tokens.Size.Size_300),
				}),

				UISizeConstraint = React.createElement("UISizeConstraint", {
					MaxSize = Vector2.new(800 * joined.widthPercentage, 1000),
				}),
			}
		),
	})
end

return PendingShimmerBubble