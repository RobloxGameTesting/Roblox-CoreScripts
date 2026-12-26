local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local object = dependencies.LuauPolyfill.Object

local rect = Rect.new(10, 10, 11, 11)

local v = {
	isIncoming = false,
	hasTail = false,
	padding = 12,
	LayoutOrder = 0,
	isPending = false,
	[React.Change.AbsoluteSize] = function(_) end,

	overrideImageColor = false,
}

local function ChatBubbleContainer(props)
	local state, setState = React.useState(0)
	local fn = props[React.Change.AbsoluteSize] or v[React.Change.AbsoluteSize]

	return UIBlox.Style.withStyle(function(p)
		local children = props.children or {}
		local hasTail = props.hasTail or v.hasTail
		local isIncoming = props.isIncoming or v.isIncoming
		local isPending = props.isPending or v.isPending

		local v2
		if isIncoming then
			v2 = p.Theme.UIDefault
		elseif isPending then
			v2 = p.Theme.UIMuted
		else
			v2 = p.Theme.UIEmphasis
		end

		local color = v2.Color
		local transparency = v2.Transparency

		if props.overrideImageColor or v.overrideImageColor then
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
		local udim = isIncoming and UDim2.new(0, 6, 0, 0) or UDim2.new(1, -6, 0, 0)
		local image2 = isIncoming and "rbxasset://textures/ui/LuaChat/9-slice/chat-bubble-tip.png"
			or "rbxasset://textures/ui/LuaChat/9-slice/chat-bubble-self-tip.png"
		local udim_2 = isIncoming and UDim2.new(0, 0, 0, 0) or UDim2.new(1, 0, 0, 0)
		local udim_3 = UDim.new(0, props.padding or v.padding)

		return React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.new(0, state + 6, 0, 0),
			LayoutOrder = props.LayoutOrder or v.LayoutOrder,
			BackgroundTransparency = 1,
		}, {
			bubble = React.createElement("ImageLabel", {
				AutomaticSize = Enum.AutomaticSize.XY,
				Size = UDim2.new(0, state, 0, 0),
				AnchorPoint = isIncoming and Vector2.new(0, 0) or Vector2.new(1, 0),
				BackgroundTransparency = 1,
				ImageColor3 = color,
				Image = image,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = rect,
				ImageTransparency = transparency,
				Position = udim,
				[React.Change.AbsoluteSize] = function(p)
					fn(p)
				end,
			}, object.assign(table.clone(children), {
				["$margin"] = React.createElement("UIPadding", {
					PaddingBottom = udim_3,
					PaddingTop = udim_3,
					PaddingRight = udim_3,
					PaddingLeft = udim_3,
				}),
				["$layout"] = React.createElement("UIListLayout", {
					[React.Change.AbsoluteContentSize] = function(p)
						setState(p.AbsoluteContentSize.X + udim_3.Offset * 2)
					end,
				}),
			})),
			tail = React.createElement("ImageLabel", {
				AnchorPoint = isIncoming and Vector2.new(0, 0) or Vector2.new(1, 0),
				Size = UDim2.new(0, 6, 0, 6),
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