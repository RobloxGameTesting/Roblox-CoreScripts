local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Cryo = require(parent4.Cryo)
local React = require(parent4.React)
local ReactOtter = require(parent4.ReactOtter)
local StyleTypes = require(parent2.Style.StyleTypes)
local useStyle = require(parent3.Core.Style.useStyle)
local NavigationBarAlignment = require(parent2.Navigation.Enum.NavigationBarAlignment)

local v = {
	visible = true,
	zIndex = 1,
	animated = false,
	maxWidth = 600,
	animationConfig = {
		dampingRatio = 1,
		frequency = 3,
	},
}

local function NavigationBar(props)
	assert(#props.items > 0, "At least one item should be present!")
	local joined = Cryo.Dictionary.join(v, props)
	local style = useStyle()
	local state, setState = React.useState(if joined.size then joined.size.Y.Offset else 0)
	local offset = if joined.paddings and joined.paddings.Top then joined.paddings.Top else style.Tokens.Size.Size_150
	local offset2
	if joined.paddings and joined.paddings.Bottom then
		offset2 = joined.paddings.Bottom
	else
		offset2 = style.Tokens.Size.Size_150
	end
	local offset3
	if joined.paddings and joined.paddings.Left then
		offset3 = joined.paddings.Left
	else
		offset3 = style.Tokens.Size.Size_150
	end
	local offset4
	if joined.paddings and joined.paddings.Right then
		offset4 = joined.paddings.Right
	else
		offset4 = style.Tokens.Size.Size_150
	end
	local horizontalAlignment
	local spaceAround
	if joined.alignment == NavigationBarAlignment.Left then
		horizontalAlignment = Enum.HorizontalAlignment.Left
	elseif joined.alignment == NavigationBarAlignment.EvenlyDistributed then
		spaceAround = Enum.UIFlexAlignment.SpaceAround
		horizontalAlignment = Enum.HorizontalAlignment.Center
	else
		error("NavigationBar Alignment type is incorrect!")
	end

	local callback = React.useCallback(function(guiObject)
		if joined.visibility or joined.animated then
			setState(guiObject.AbsoluteSize.Y)
		end
	end, { joined.visibility, joined.animated })
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)
	React.useEffect(function()
		if not joined.visibility and joined.animated then
			if joined.isVisible then
				fn(ReactOtter.spring(0, joined.animationConfig))
			else
				fn(ReactOtter.spring(state, joined.animationConfig))
			end
		end
		return nil
	end, { joined.visibility, joined.animated, joined.isVisible, state, joined.animationConfig })

	local children = {
		Constraint = if joined.maxWidth ~= nil
			then React.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(joined.maxWidth, math.huge),
			})
			else nil,

		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, offset),
			PaddingBottom = UDim.new(0, offset2),
			PaddingLeft = UDim.new(0, offset3),
			PaddingRight = UDim.new(0, offset4),
		}),
		Layout = React.createElement("UIListLayout", {
			Padding = joined.spacing,
			SortOrder = Enum.SortOrder.Name,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalFlex = spaceAround,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
	}
	for selection, item in ipairs(joined.items) do
		local flag = selection == joined.selection
		children[tostring(selection)] = joined.renderItem(item, flag)
	end

	local position = if joined.visibility
		then joined.visibility:map(function(value: number): UDim2
			local product = (1 - value) * state
			return UDim2.new(0, 0, 0, math.floor(product + 0.5))
		end)
		else animatedBinding:map(function(value: number)
			return UDim2.new(0, 0, 0, math.floor(value + 0.5))
		end)

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		ClipsDescendants = joined.clipsDescendants,
		Size = joined.size,
		AutomaticSize = joined.automaticSize,
		Position = joined.position,
		Visible = joined.visible,
		[React.Change.AbsoluteSize] = callback,
	}, {
		AnimatedFrame = React.createElement("Frame", {
			Active = joined.active,
			Position = position,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			AutomaticSize = joined.automaticSize,
			BackgroundColor3 =
				if joined.backgroundColor then joined.backgroundColor.Color else style.Theme.NavigationBar.Color,
			BackgroundTransparency = if joined.backgroundColor
				then joined.backgroundColor.Transparency
				else style.Theme.NavigationBar.Transparency,
			Selectable = false,
			Visible = joined.visible,
			ZIndex = joined.zIndex,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				HorizontalAlignment = horizontalAlignment,
			}),
			InnerFrame = React.createElement("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				AutomaticSize = joined.automaticSize,
			}, children),
		}),
	})
end

return NavigationBar