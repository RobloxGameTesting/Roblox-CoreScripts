local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Constants = require(AvatarExperienceProfilePictureEditor.Constants)

local useTokens = Foundation.Hooks.useTokens

local function createCompositionGridLine(props) -- 4 equivalent calls inferred from this helper
	return React.createElement("Frame", {
		Size = props.size,
		Position = props.position,
		AnchorPoint = props.anchorPoint,
		BackgroundColor3 = props.color,
		BackgroundTransparency = props.transparency,
		BorderSizePixel = 0,
		Active = false,
	})
end

local function buildCompositionGridChildren(thickness: number, color: Color3, transparency: number)
	local vector2 = Vector2.new(0.5, 0)
	local vector2_2 = Vector2.new(0, 0.5)
	local udim = UDim2.new(0, thickness, 1, 0)
	local udim_2 = UDim2.new(1, 0, 0, thickness)

	return {
		VerticalLine1 = createCompositionGridLine({ -- inferred equivalent call
			size = udim,
			position = UDim2.fromScale(1 / 3, 0),
			anchorPoint = vector2,
			color = color,
			transparency = transparency,
		}),
		VerticalLine2 = createCompositionGridLine({ -- inferred equivalent call
			size = udim,
			position = UDim2.fromScale(2 / 3, 0),
			anchorPoint = vector2,
			color = color,
			transparency = transparency,
		}),
		HorizontalLine1 = createCompositionGridLine({ -- inferred equivalent call
			size = udim_2,
			position = UDim2.fromScale(0, 1 / 3),
			anchorPoint = vector2_2,
			color = color,
			transparency = transparency,
		}),
		HorizontalLine2 = createCompositionGridLine({ -- inferred equivalent call
			size = udim_2,
			position = UDim2.fromScale(0, 2 / 3),
			anchorPoint = vector2_2,
			color = color,
			transparency = transparency,
		}),
	}
end

local function PreviewCutoutOverlay(props)
	local tokens = useTokens()
	local xOffset = math.max(0, math.floor((props.width - props.cutoutSize) / 2 + 0.5))
	local yOffset = math.max(0, props.height - props.cutoutTopOffset - props.cutoutSize)
	local overMedia_100 = tokens.Color.OverMedia.OverMedia_100
	local color3 = overMedia_100.Color3
	local transparency = overMedia_100.Transparency or 0.35
	local emphasis = tokens.Color.Stroke.Emphasis
	local emphasisColor3 = emphasis.Color3
	local emphasisTransparency = emphasis.Transparency or 0.84
	local thickness = math.max(1, math.floor(tokens.Stroke.Standard + 0.5))
	local rounded = math.floor(props.cutoutSize * Constants.CircleCutoutHoleDiameterFraction + 0.5)
	local clamped = math.max(0, math.floor((props.cutoutSize - rounded) / 2 + 0.5))

	local yOffset2 = props.cutoutTopOffset + clamped
	local xOffset2 = xOffset + props.cutoutSize * 0.5
	local yOffset3 = props.cutoutTopOffset + props.cutoutSize * 0.5
	local clamped2 = math.max(1, rounded - thickness)
	return React.createElement(React.Fragment, nil, {
		DimTop = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, props.cutoutTopOffset),
			BackgroundColor3 = color3,
			BackgroundTransparency = transparency,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
		}),
		DimLeft = React.createElement("Frame", {
			Size = UDim2.fromOffset(xOffset, props.cutoutSize),
			Position = UDim2.fromOffset(0, props.cutoutTopOffset),
			BackgroundColor3 = color3,
			BackgroundTransparency = transparency,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
		}),
		DimRight = React.createElement("Frame", {
			Size = UDim2.fromOffset(xOffset, props.cutoutSize),
			Position = UDim2.fromOffset(xOffset + props.cutoutSize, props.cutoutTopOffset),
			BackgroundColor3 = color3,
			BackgroundTransparency = transparency,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
		}),
		DimBottom = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, yOffset),
			Position = UDim2.fromOffset(0, props.cutoutTopOffset + props.cutoutSize),
			BackgroundColor3 = color3,
			BackgroundTransparency = transparency,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 2,
		}),
		CompositionGrid = React.createElement("Frame", {
			Size = UDim2.fromOffset(rounded, rounded),
			Position = UDim2.fromOffset(xOffset + clamped, yOffset2),
			BackgroundTransparency = 1,
			Active = false,
			ZIndex = 2,
		}, buildCompositionGridChildren(thickness, emphasisColor3, emphasisTransparency)),
		Cutout = React.createElement("ImageLabel", {
			Image = Constants.CircleCutoutAsset,
			ImageColor3 = color3,
			ImageTransparency = transparency,
			Size = UDim2.fromOffset(props.cutoutSize, props.cutoutSize),
			Position = UDim2.fromOffset(xOffset, props.cutoutTopOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 3,
		}),
		CutoutBorder = React.createElement("Frame", {
			Size = UDim2.fromOffset(clamped2, clamped2),
			Position = UDim2.fromOffset(xOffset2, yOffset3),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Active = false,
			ZIndex = 4,
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
			UIStroke = React.createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = emphasisColor3,
				Transparency = emphasisTransparency,
				Thickness = thickness,
			}),
		}),
		ProfileFrame = if props.frameImage
			then React.createElement("ImageLabel", {
				Image = props.frameImage,
				Size = UDim2.fromOffset(rounded, rounded),
				Position = UDim2.fromOffset(xOffset2, yOffset3),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ScaleType = Enum.ScaleType.Fit,
				Active = false,
				ZIndex = 5,
			})
			else nil,
	})
end

return PreviewCutoutOverlay