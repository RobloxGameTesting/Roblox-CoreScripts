local SplitPane = script:FindFirstAncestor("SplitPane")
local parent = SplitPane.Parent

local React = require(parent.React)
local useDeviceInsets = require(parent.Responsive).useDeviceInsets

local function dimPanel(name: string, position: UDim2, size: UDim2, backgroundTransparency: number?)
	return React.createElement("TextButton", {
		Name = name,
		Position = position,
		Size = size,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = backgroundTransparency or 0.5,
		BorderSizePixel = 0,
		Active = true,
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
	})
end

local function spotlightRing(xOffset: number, yOffset: number, x: number, y: number, offset: number)
	return React.createElement("Frame", {
		Name = "SpotlightRing",
		Position = UDim2.fromOffset(xOffset, yOffset),
		Size = UDim2.fromOffset(x - xOffset, y - yOffset),
		BackgroundTransparency = 1,
		ZIndex = 2,
	}, {
		Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, offset) }),
		Stroke = React.createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Transparency = 0.7,
			Thickness = 1,
		}),
	})
end

local function cornerDim(name: string, position: UDim2, position2: UDim2, offset: number)
	return React.createElement("TextButton", {
		Name = name,
		Position = position,
		Size = UDim2.fromOffset(offset, offset),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Active = true,
		AutoButtonColor = false,
		Selectable = false,
		Text = "",
	}, {
		Mask = React.createElement("ImageLabel", {
			Image = "rbxasset://textures/ui/AvatarExperience/CircleCutoutLargeNoBorder.png",
			ImageColor3 = Color3.new(0, 0, 0),
			ImageTransparency = 0.5,
			Position = position2,
			Size = UDim2.fromOffset(offset * 2, offset * 2),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}),
	})
end

local function SplitPaneEducationalTourScrim(props)
	local deviceInsets = useDeviceInsets()
	local rect
	if props.targetRect ~= nil then
		rect = Rect.new(
			props.targetRect.Min.X + deviceInsets.left,
			props.targetRect.Min.Y + deviceInsets.top,
			props.targetRect.Max.X + deviceInsets.left,
			props.targetRect.Max.Y + deviceInsets.top
		)
	end

	local children

	if rect == nil and props.dimEndX ~= nil then
		children = {
			HomeDim = dimPanel("HomeDim", UDim2.fromScale(0, 0), UDim2.new(0, props.dimEndX + deviceInsets.left, 1, 0)),
		}
	elseif rect == nil then
		children = {
			Dim = dimPanel("Dim", UDim2.fromScale(0, 0), UDim2.fromScale(1, 1), if props.isTransparent then 1 else nil),
		}
	else
		local x = rect.Min.X
		local y = rect.Min.Y
		local x2 = rect.Max.X
		local y2 = rect.Max.Y
		local offset = math.min(x2 - x, y2 - y) / 2

		children = {
			Top = dimPanel("Top", UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, y)),
			Bottom = dimPanel("Bottom", UDim2.new(0, 0, 0, y2), UDim2.new(1, 0, 1, -y2)),
			Left = dimPanel("Left", UDim2.new(0, 0, 0, y), UDim2.new(0, x, 0, y2 - y)),
			Right = dimPanel("Right", UDim2.new(0, x2, 0, y), UDim2.new(1, -x2, 0, y2 - y)),
			TopLeftCorner = cornerDim("TopLeftCorner", UDim2.fromOffset(x, y), UDim2.fromOffset(0, 0), offset),
			TopRightCorner = cornerDim(
				"TopRightCorner",
				UDim2.fromOffset(x2 - offset, y),
				UDim2.fromOffset(-offset, 0),
				offset
			),
			BottomLeftCorner = cornerDim(
				"BottomLeftCorner",
				UDim2.fromOffset(x, y2 - offset),
				UDim2.fromOffset(0, -offset),
				offset
			),
			BottomRightCorner = cornerDim(
				"BottomRightCorner",
				UDim2.fromOffset(x2 - offset, y2 - offset),
				UDim2.fromOffset(-offset, -offset),
				offset
			),
			SpotlightRing = spotlightRing(x, y, x2, y2, offset),
		}
	end

	return React.createElement("Frame", {
		Name = "SplitPaneEducationalTourScrim",
		Position = UDim2.fromOffset(-deviceInsets.left, -deviceInsets.top),
		Size = UDim2.new(1, deviceInsets.left + deviceInsets.right, 1, deviceInsets.top + deviceInsets.bottom),
		BackgroundTransparency = 1,
	}, children)
end

return SplitPaneEducationalTourScrim