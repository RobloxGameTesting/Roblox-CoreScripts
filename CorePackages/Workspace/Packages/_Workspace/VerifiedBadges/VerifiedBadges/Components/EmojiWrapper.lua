local VerifiedBadges = script:FindFirstAncestor("VerifiedBadges")

local Cryo = require(VerifiedBadges.Parent.Cryo)
local Foundation = require(VerifiedBadges.Parent.Foundation)
local React = require(VerifiedBadges.Parent.React)
local ReactRoblox = require(VerifiedBadges.Parent.ReactRoblox)
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local v = {
	anchorPoint = Vector2.new(),
	position = UDim2.new(),
	color = Color3.fromHex("#fff"),
	font = Enum.Font.Gotham,
	size = UDim2.fromScale(1, 0),
	automaticSize = Enum.AutomaticSize.XY,
	verticalAlignment = Enum.VerticalAlignment.Center,
}

local function EmojiWrapper(props)
	local joined = Cryo.Dictionary.join(v, props)

	if joined.children then
		assert(React.Children.count(joined.children) <= 1, "EmojiWrapper can only contain one child")
	end

	if joined.emoji == "" then
		return joined.children
	end

	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(-1)

	local callback = React.useCallback(function(guiObject)
		local v
		if joined.maximumEmojiSize then
			v = math.min(guiObject.AbsoluteSize.Y, joined.maximumEmojiSize)
		else
			v = guiObject.AbsoluteSize.Y
		end

		if v ~= state2 then
			setState2(state)
			setState(v)
		end
	end, { state, state2 })

	return React.createElement("Frame", {
		LayoutOrder = joined.layoutOrder,
		AnchorPoint = joined.anchorPoint,
		Position = joined.position,
		Size = joined.size,
		AutomaticSize = joined.automaticSize,
		BackgroundTransparency = 1,
	}, {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = joined.horizontalAlignment,
			VerticalAlignment = joined.verticalAlignment,
			Padding = UDim.new(0, -state),
		}),

		ChildrenWrapper = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			[ReactRoblox.Change.AbsoluteSize] = callback,
		}, {
			Padding = React.createElement("UIPadding", { PaddingRight = UDim.new(0, state) }),

			Children = React.createElement(React.Fragment, nil, joined.children),
		}),

		Emoji = React.createElement("TextLabel", {
			LayoutOrder = 2,
			Text = joined.emoji,
			FontFace = normalizeFontFace(joined.font),
			TextColor3 = joined.color,
			TextSize = state,
			BackgroundTransparency = 1,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextXAlignment = Enum.TextXAlignment.Center,
			Size = UDim2.fromOffset(state, state),
		}, {
			Button = props.onActivated and React.createElement("ImageButton", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				[ReactRoblox.Event.Activated] = props.onActivated,
			}),
			UITextSizeConstraint = React.createElement("UITextSizeConstraint", {
				MaxTextSize = math.max(state, 1),
				MinTextSize = 0,
			}),
		}),
	})
end

return EmojiWrapper