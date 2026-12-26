local TextService = game:GetService("TextService")
local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)

local NoticeText = Roact.PureComponent:extend("NoticeText")
NoticeText.defaultProps = {
	AnchorPoint = Vector2.new(0, 0),
	Font = Enum.Font.Gotham,
	HorizontalAlignment = Enum.HorizontalAlignment.Left,
	LayoutOrder = 1,
	Position = UDim2.new(0, 0, 0, 0),
	Text = "PLACEHOLDER Not everyone in this chat can see your message.",
	TextColor3 = nil,
	TextSize = 17,
	TextTransparency = nil,
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	[Roact.Change.AbsoluteSize] = function() end,

	margin = {
		top = 0,
		left = 0,
		right = 0,
		bottom = 0,
	},
	maxWidth = 0,
	width = UDim.new(1, 0),
}

function NoticeText:render()
	local maxWidth = self.props.maxWidth
	local sum = self.props.margin.left + self.props.margin.right
	local x = math.max(0, maxWidth - sum)

	local vector2 = Vector2.new(x, math.huge)
	local textSize = TextService:GetTextSize(self.props.Text, self.props.TextSize, self.props.Font, vector2)

	return Roact.createElement("Frame", {
		AnchorPoint = self.props.AnchorPoint,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = self.props.LayoutOrder,
		Position = self.props.Position,
		[Roact.Change.AbsoluteSize] = self.props[Roact.Change.AbsoluteSize],
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(self.props.width, UDim.new(0, 0)),
	}, {
		Layout = Roact.createElement("UIListLayout", {
			HorizontalAlignment = self.props.HorizontalAlignment,
		}),
		Padding = Roact.createElement("UIPadding", {
			PaddingBottom = UDim.new(0, self.props.margin.bottom),
			PaddingRight = UDim.new(0, self.props.margin.right),
			PaddingLeft = UDim.new(0, self.props.margin.left),
			PaddingTop = UDim.new(0, self.props.margin.top),
		}),
		NoticeText = Roact.createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Font = self.props.Font,
			Text = self.props.Text,
			TextColor3 = self.props.TextColor3,
			TextSize = self.props.TextSize,
			TextTransparency = self.props.TextTransparency,
			TextWrapped = self.props.TextWrapped,
			TextXAlignment = self.props.TextXAlignment,
			TextYAlignment = self.props.TextYAlignment,
			Size = UDim2.fromOffset(math.ceil(textSize.X), math.ceil(textSize.Y)),
		}, {
			SizeConstraint = Roact.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(x, math.huge),
			}),
		}),
	})
end

return NoticeText