local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local BlurDirection = require(parent.Enums.BlurDirection)

local function getImageRect(direction, imageSize: Vector2)
	local x, y = imageSize.X, imageSize.Y

	if direction == BlurDirection.Up then
		return Vector2.new(0, 0), Vector2.new(x, 1)
	elseif direction == BlurDirection.Down then
		return Vector2.new(0, y - 1), Vector2.new(x, 1)
	elseif direction == BlurDirection.Left then
		return Vector2.new(0, 0), Vector2.new(1, y)
	elseif direction == BlurDirection.Right then
		return Vector2.new(x - 1, 0), Vector2.new(1, y)
	end

	return nil
end

local function getGradientRotation(direction): number? -- 1 equivalent call inferred from this helper
	if direction == BlurDirection.Up then
		return 270
	elseif direction == BlurDirection.Down then
		return 90
	elseif direction == BlurDirection.Left then
		return 180
	elseif direction == BlurDirection.Right then
		return 0
	end

	return nil
end

local function getRadialGradientPosition(direction): UDim2?
	if direction == BlurDirection.Up then
		return UDim2.fromScale(0.5, 1)
	elseif direction == BlurDirection.Down then
		return UDim2.fromScale(0.5, 0)
	elseif direction == BlurDirection.Left then
		return UDim2.fromScale(1, 0.5)
	elseif direction == BlurDirection.Right then
		return UDim2.fromScale(0, 0.5)
	end

	return nil
end

local function getTransparency(p: number, transparencyBinding)
	if not transparencyBinding then
		return p
	end

	return transparencyBinding:map(function(value)
		return p + (1 - p) * value
	end)
end

local function ImageBlurEffect(props)
	local color = if props.gradientColor then props.gradientColor else Color3.new(0, 0, 0)
	local imageRect, imageRectSize = getImageRect(props.direction, props.imageSize)
	local radialGradientPosition = getRadialGradientPosition(props.direction)

	local transparency = React.useMemo(function()
		return getTransparency(0, props.transparencyBinding)
	end, { props.transparencyBinding })

	local transparency2 = React.useMemo(function()
		return getTransparency(0.9, props.transparencyBinding)
	end, { props.transparencyBinding })

	local transparency3 = React.useMemo(function()
		return getTransparency(0.8, props.transparencyBinding)
	end, { props.transparencyBinding })

	return React.createElement("ImageLabel", {
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Image = props.image,
		ImageRectOffset = imageRect,
		ImageRectSize = imageRectSize,
		ImageTransparency = transparency,
		Position = props.Position,
		ScaleType = Enum.ScaleType.Crop,
		Size = props.Size,
		ZIndex = props.ZIndex,
	}, {
		UIGradient = React.createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, color),
			}),
			Rotation = getGradientRotation(props.direction), -- inferred equivalent call
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(0.5, 0.5),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),

		RadialBlur = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/shadowblurmask.png",
			ImageTransparency = transparency2,
			Position = radialGradientPosition,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(2, 2),
			ZIndex = 1,
		}),

		SoftEdges = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/VR/edgeBlur.png",
			ImageTransparency = transparency3,
			Position = radialGradientPosition,
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1.5, 2),
			ZIndex = 2,
		}),
	})
end

return ImageBlurEffect