local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local RoactFitComponents = dependencies.RoactFitComponents
local FitFrameOnAxis = RoactFitComponents.FitFrameOnAxis
local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox

local rect = Rect.new(10, 10, 11, 11)

local ChatBubbleContainer = Roact.PureComponent:extend("ChatBubbleContainer")
ChatBubbleContainer.TAIL_WIDTH = 6

ChatBubbleContainer.defaultProps = {
	isIncoming = false,
	hasTail = false,
	padding = 12,
	LayoutOrder = 0,
	isPending = false,
	[Roact.Change.AbsoluteSize] = function() end,

	overrideImageColor = false,
}

function ChatBubbleContainer:init()
	self.bubbleSize, self.updateBubbleSize = Roact.createBinding(Vector2.new(0, 0))
end

function ChatBubbleContainer:render()
	return UIBlox.Style.withStyle(function(p)
		local children = self.props[Roact.Children] or {}
		local hasTail = self.props.hasTail
		local isIncoming = self.props.isIncoming
		local isPending = self.props.isPending

		local v
		if isIncoming then
			v = p.Theme.UIDefault
		elseif isPending then
			v = p.Theme.UIMuted
		else
			v = p.Theme.UIEmphasis
		end

		local color = v.Color
		local transparency = v.Transparency

		if self.props.overrideImageColor then
			color = nil
			if not isPending then
				transparency = nil
			end
		end

		local image = "rbxasset://textures/ui/LuaChat/9-slice/chat-bubble-self2.png"
		if hasTail then
			image = isIncoming and "rbxasset://textures/ui/LuaChat/9-slice/chat-bubble.png"
				or "rbxasset://textures/ui/LuaChat/9-slice/chat-bubble-self.png"
		end
		local udim = isIncoming and UDim2.new(0, self.TAIL_WIDTH, 0, 0) or UDim2.new(1, -self.TAIL_WIDTH, 0, 0)
		local image2 = isIncoming and "rbxasset://textures/ui/LuaChat/9-slice/chat-bubble-tip.png"
			or "rbxasset://textures/ui/LuaChat/9-slice/chat-bubble-self-tip.png"
		local udim_2 = isIncoming and UDim2.new(0, 0, 0, 0) or UDim2.new(1, 0, 0, 0)

		return Roact.createElement("Frame", {
			Size = self.bubbleSize:map(function(vector)
				return UDim2.new(0, vector.X + self.TAIL_WIDTH, 0, vector.Y)
			end),
			LayoutOrder = self.props.LayoutOrder,
			BackgroundTransparency = 1,
		}, {
			bubble = Roact.createElement(FitFrameOnAxis, {
				AnchorPoint = isIncoming and Vector2.new(0, 0) or Vector2.new(1, 0),
				axis = FitFrameOnAxis.Axis.Both,
				BackgroundTransparency = 1,
				ImageColor3 = color,
				ImageSet = {
					Image = image,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = rect,
				},
				ImageTransparency = transparency,
				margin = RoactFitComponents.Rect.square(self.props.padding),
				Position = udim,
				[Roact.Change.AbsoluteSize] = function(guiObject)
					self.updateBubbleSize(guiObject.AbsoluteSize)
					self.props[Roact.Change.AbsoluteSize](guiObject)
				end,
			}, children),
			tail = Roact.createElement("ImageLabel", {
				AnchorPoint = isIncoming and Vector2.new(0, 0) or Vector2.new(1, 0),
				Size = UDim2.new(0, self.TAIL_WIDTH, 0, self.TAIL_WIDTH),
				BackgroundTransparency = 1,
				ImageColor3 = color,
				Position = udim_2,
				Image = image2,
				ImageTransparency = transparency,
				Visible = hasTail,
			}),
		})
	end)
end

return ChatBubbleContainer