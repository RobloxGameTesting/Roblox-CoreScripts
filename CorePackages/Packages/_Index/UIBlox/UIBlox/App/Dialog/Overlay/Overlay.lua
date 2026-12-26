local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent
local React = require(parent5.React)
local core = parent4.Core
local useStyle = require(core.Style.useStyle)

local ReactOtter = require(parent5.ReactOtter)

local options = {
	dampingRatio = 1,
	frequency = 3,
}

local rotations = {
	top = 270,
	topRight = 305,
	right = 0,
	bottomRight = 45,
	bottom = 90,
	bottomLeft = 135,
	left = 180,
	topLeft = 225,
}

local function Overlay(props)
	local style = useStyle()
	local theme = style.Theme

	local v = if props.showGradient then 0 else 1
	local backgroundTransparency, fn = ReactOtter.useAnimatedBinding(v)

	React.useEffect(function()
		if props.showGradient == false then
			fn(ReactOtter.spring(1, options))
		else
			fn(ReactOtter.spring(0, options))
		end
	end, { props.showGradient })

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = props.ZIndex,
	}, {
		Overlay = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = theme.Overlay.Color,
			BackgroundTransparency = theme.Overlay.Transparency,
			ZIndex = 1,
		}),
		Gradient = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = backgroundTransparency,
			ZIndex = 2,
		}, {
			UIGradient = React.createElement("UIGradient", {
				Rotation = rotations[props.gradientDirection],
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
					ColorSequenceKeypoint.new(1, Color3.new(0, 0, 0)),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 0.89),
				}),
			}),
		}),
	})
end

return Overlay