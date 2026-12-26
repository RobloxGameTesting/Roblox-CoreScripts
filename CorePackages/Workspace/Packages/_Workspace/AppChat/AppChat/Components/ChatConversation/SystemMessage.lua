local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Roact = require(parent.Roact)
local memoize = require(parent.AppCommonLib).memoize
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local withStyle = UIBlox.Style.withStyle

local SystemMessage = Roact.PureComponent:extend("SystemMessage")
SystemMessage.defaultProps = {
	LayoutOrder = nil,
	Text = "PLACEHOLDER This message could not be displayed",
	maxWidth = 250,
}

function SystemMessage:init()
	self.calculateSize = memoize(function(p, x, p2, p3)
		return GetTextSize(p, p3, p2, Vector2.new(x, 1000))
	end)
end

function SystemMessage:render()
	return withStyle(function(props)
		local captionBody = props.Font.CaptionBody
		local textSize = props.Font.BaseSize * captionBody.RelativeSize

		local size = self.calculateSize(
			self.props.Text,
			self.props.maxWidth,
			props.Tokens.Typography.BodySmall.Font,
			textSize
		)

		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = self.props.LayoutOrder,
			Size = UDim2.new(1, 0, 0, 30 + size.Y + 8),
		}, {
			UiListLayout = Roact.createElement("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			Padding = Roact.createElement("UIPadding", { PaddingTop = UDim.new(0, 20) }),
			GreyBox = Roact.createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BorderSizePixel = 0,
				Image = "rbxasset://textures/ui/LuaChat/9-slice/system-message.png",
				ImageTransparency = 1,
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Position = UDim2.new(0.5, 0, 0.5, 0),
				ScaleType = Enum.ScaleType.Slice,
				Size = UDim2.new(
					0,
					math.min(self.props.maxWidth, size.X) + 12,
					0,
					size.Y + 8
				),
				SliceCenter = Rect.new(3, 3, 4, 4),
			}, {
				SystemText = Roact.createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					FontFace = normalizeFontFace(props.Tokens.Typography.BodySmall.Font),
					Position = UDim2.new(0.5, 0, 0.5, 0),
					Size = UDim2.new(1, 0, 1, 0),
					Text = self.props.Text,
					TextColor3 = props.Theme.TextDefault.Color,
					TextSize = textSize,
					TextTransparency = props.Theme.TextDefault.Transparency,
					TextWrapped = true,
				}),
			}),
		})
	end)
end

return SystemMessage