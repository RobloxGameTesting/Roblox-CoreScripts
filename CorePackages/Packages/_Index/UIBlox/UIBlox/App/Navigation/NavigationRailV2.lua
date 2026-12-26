local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local Cryo = require(parent4.Cryo)
local React = require(parent4.React)
local ReactOtter = require(parent4.ReactOtter)
local StyleTypes = require(parent2.Style.StyleTypes)
local useStyle = require(parent3.Core.Style.useStyle)
local NavigationRailAlignment = require(parent2.Navigation.Enum.NavigationRailAlignment)

local v = {
	visible = true,
	isVisible = true,
	zIndex = 1,
	animated = false,
	animationConfig = {
		dampingRatio = 1,
		frequency = 3,
	},
}

local function NavigationRail(props)
	assert(#props.items > 0, "At least one item should be present!")
	local joined = Cryo.Dictionary.join(v, props)
	local style = useStyle()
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
	local verticalAlignment
	if joined.alignment == NavigationRailAlignment.Justified then
		verticalAlignment = Enum.VerticalAlignment.Top
	elseif joined.alignment == NavigationRailAlignment.Centered then
		verticalAlignment = Enum.VerticalAlignment.Center
	else
		error("NavigationRail alignment type is incorrect!")
	end

	local state, setState = React.useState(if joined.size then joined.size.X.Offset else 0)
	local callback = React.useCallback(function(guiObject)
		if joined.animated then
			setState(guiObject.AbsoluteSize.X)
		end
	end, { joined.animated })

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(if joined.animated and not joined.isVisible then -state else 0)
	React.useEffect(function()
		if joined.animated then
			if joined.isVisible then
				fn(ReactOtter.spring(0, joined.animationConfig))
			else
				fn(ReactOtter.spring(-state, joined.animationConfig))
			end
		end
		return nil
	end, { joined.animated, joined.isVisible, state, joined.animationConfig })

	local children = {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = joined.spacing,
			SortOrder = Enum.SortOrder.Name,
		}),
	}
	local children2 = {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = joined.spacing,
			SortOrder = Enum.SortOrder.Name,
		}),
	}
	local flag = false
	for selection, item in ipairs(joined.items) do
		local flag2 = selection == joined.selection
		if item.isSecondary then
			flag = true
			children2[tostring(selection)] = joined.renderItem(item, flag2)
		else
			children[tostring(selection)] = joined.renderItem(item, flag2)
		end
	end

	local position = animatedBinding:map(function(value: number)
		return UDim2.new(0, math.floor(value + 0.5), 0, 0)
	end)

	if joined.leadingComponent then
		children["0"] = joined.leadingComponent
	end
	if joined.trailingComponent then
		children[":"] = joined.trailingComponent
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		ClipsDescendants = joined.clipsDescendants,
		Size = joined.size,
		Position = joined.position,
		Visible = joined.visible,
		ZIndex = joined.zIndex,
		[React.Change.AbsoluteSize] = callback,
	}, {
		AnimatedFrame = React.createElement("Frame", {
			Position = position,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 =
				if joined.backgroundColor then joined.backgroundColor.Color else style.Theme.NavigationBar.Color,
			BackgroundTransparency = if joined.backgroundColor
				then joined.backgroundColor.Transparency
				else style.Theme.NavigationBar.Transparency,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, offset),
				PaddingBottom = UDim.new(0, offset2),
				PaddingLeft = UDim.new(0, offset3),
				PaddingRight = UDim.new(0, offset4),
			}),
			MainFrame = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = verticalAlignment,
					Padding = UDim.new(0, style.Tokens.Size.Size_400),
				}),
				PrimaryItems = React.createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
				}, children),
				CenteredSecondaryItems = if flag and joined.alignment == NavigationRailAlignment.Centered
					then React.createElement("Frame", {
						BackgroundTransparency = 1,
						LayoutOrder = 2,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
					}, children2)
					else nil,
			}),

			JustifiedSecondaryItems = if flag and joined.alignment == NavigationRailAlignment.Justified
				then React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
				}, children2)
				else nil,
		}),
	})
end

return NavigationRail