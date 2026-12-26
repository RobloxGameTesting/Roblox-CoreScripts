local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local useStyle = require(parent4.Core.Style.useStyle)
local ImageSetComponent = require(parent4.Core.ImageSet.ImageSetComponent)
local Images = require(parent5.UIBlox.App.ImageSet.Images)
local ImagesTypes = require(parent3.ImageSet.ImagesTypes)
local StyleTypes = require(parent4.App.Style.StyleTypes)

local function renderHalfCircle(props, style)
	local layoutOrder = props.layoutOrder
	local isLeft = props.isLeft
	local rotation = props.rotation
	local progressImage = props.progressImage

	local iconDefault = style.Theme.IconDefault
	local divider = style.Theme.Divider

	return React.createElement("Frame", {
		LayoutOrder = layoutOrder,
		Size = UDim2.fromScale(0.5, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		CircleImage = React.createElement(ImageSetComponent.Label, {
			Size = UDim2.fromScale(2, 1),
			AnchorPoint = if isLeft then nil else Vector2.new(0.5, 0),
			Image = progressImage,
			BackgroundTransparency = 1,
		}, {
			UIGradient = React.createElement("UIGradient", {
				Rotation = rotation,
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, iconDefault.Color),
					ColorSequenceKeypoint.new(0.499, iconDefault.Color),
					ColorSequenceKeypoint.new(0.5, divider.Color),
					ColorSequenceKeypoint.new(1, divider.Color),
				}),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, iconDefault.Transparency),
					NumberSequenceKeypoint.new(0.499, iconDefault.Transparency),
					NumberSequenceKeypoint.new(0.5, divider.Transparency),
					NumberSequenceKeypoint.new(1, divider.Transparency),
				}),
			}),
		}),
	})
end

local function ProgressIcon(props)
	local progress = props.progress
	local isHolding = props.isHolding
	local image = if isHolding then props.iconHolding else props.icon
	local radialFill
	if isHolding then
		radialFill = Images["icons/controls/keys/hold_button_assets/hold_Pressed_RadialFill"]
	else
		radialFill = Images["icons/controls/keys/hold_button_assets/hold_Unpressed_RadialFill"]
	end
	local arrow
	if isHolding then
		arrow = Images["icons/controls/keys/hold_button_assets/hold_Pressed_Arrow"]
	else
		arrow = Images["icons/controls/keys/hold_button_assets/hold_Unpressed_Arrow"]
	end
	local style = useStyle()

	local rotation = React.useMemo(function()
		return progress:map(function(value): number
			value = value or 0
			return math.clamp(value * 314 + 23, 180, 337)
		end)
	end, { progress })

	local rotation2 = React.useMemo(function()
		return progress:map(function(value): number
			value = value or 0
			return math.clamp(value * 314 + 23, 23, 180)
		end)
	end, { progress })

	local imageTransparency = React.useMemo(function()
		return progress:map(function(value: number?): number
			if value then
				return math.clamp(
					0.8 - value * 0.8,
					0,
					0.8
				)
			end

			return 0
		end)
	end, { progress })

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
	}, {
		Progress = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BorderSizePixel = 0,
			BackgroundTransparency = 1,
			ZIndex = 1,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			Left = renderHalfCircle({
				layoutOrder = 1,
				isLeft = true,
				progressImage = radialFill,
				rotation = rotation,
			}, style),
			Right = renderHalfCircle({
				layoutOrder = 2,
				progressImage = radialFill,
				rotation = rotation2,
			}, style),
		}),
		Icon = React.createElement(ImageSetComponent.Label, {
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Image = image,
			ImageColor3 = style.Theme.IconEmphasis.Color,
			ImageTransparency = imageTransparency,
			BackgroundTransparency = 1,
			ZIndex = 2,
		}),
		Arrow = React.createElement(ImageSetComponent.Label, {
			Size = UDim2.fromScale(1, 1),
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Image = arrow,
			ImageColor3 = style.Theme.IconEmphasis.Color,
			ImageTransparency = 0,
			BackgroundTransparency = 1,
			ZIndex = 3,
		}),
	})
end

return ProgressIcon