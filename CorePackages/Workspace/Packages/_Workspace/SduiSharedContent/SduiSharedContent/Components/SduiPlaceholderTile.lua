local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local SduiCompat = require(parent.SduiCompat)

local SduiPlaceholder = require(script.Parent.SduiPlaceholder)

local function SduiPlaceholderTile(props)
	local tokens = useTokens()
	local scale = tokens.Config.UI.Scale

	local imageAspectRatio
	if props.imageAspectRatio and props.imageAspectRatio > 0 then
		imageAspectRatio = props.imageAspectRatio
	else
		imageAspectRatio = 1
	end

	local lineGap = props.lineGap or tokens.Gap.XSmall
	local yOffset = (props.lineHeight or 8) * scale

	local titleLineCount = math.max(props.titleLineCount or 1, 0)
	local titleLineWidthFraction = math.clamp(props.titleLineWidthFraction or 0.7, 0, 1)

	local subtitleLineWidthFraction = math.clamp(props.subtitleLineWidthFraction or 0.55, 0, 1)

	local children = {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, lineGap),
		}),
	}

	for i = 1, titleLineCount do
		children[`TitleLine{i}`] = React.createElement(SduiPlaceholder, {
			backgroundStyle = props.backgroundStyle,
			cornerRadius = props.cornerRadius,
			layoutOrder = i,
			size = UDim2.new(titleLineWidthFraction, 0, 0, yOffset),
			transparencyBinding = props.transparencyBinding,
		})
	end

	if props.showSubtitle then
		children.SubtitleLine = React.createElement(SduiPlaceholder, {
			backgroundStyle = props.backgroundStyle,
			cornerRadius = props.cornerRadius,
			layoutOrder = titleLineCount + 1,
			size = UDim2.new(subtitleLineWidthFraction, 0, 0, yOffset),
			transparencyBinding = props.transparencyBinding,
		})
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Size = props.size or UDim2.fromScale(1, 1),
		ZIndex = props.zIndex,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Gap.Medium),
		}),
		ImageWrapper = React.createElement("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 1 / imageAspectRatio, 0),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,
		}, {
			UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = imageAspectRatio,
			}),
			ImagePlaceholder = React.createElement(SduiPlaceholder, {
				backgroundStyle = props.backgroundStyle,
				cornerRadius = props.imageCornerRadius,
				size = UDim2.fromScale(1, 1),
				transparencyBinding = props.transparencyBinding,
			}),
		}),
		LineContainer = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 2,
			Size = UDim2.fromScale(1, 0),
		}, children),
	})
end

return React.memo(SduiPlaceholderTile)