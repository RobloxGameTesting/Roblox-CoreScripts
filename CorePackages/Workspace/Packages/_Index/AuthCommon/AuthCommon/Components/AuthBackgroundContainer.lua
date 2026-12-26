local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AuthBackgroundConstants = require(AuthCommon.Common.AuthBackgroundConstants)

local Background2026 = AuthBackgroundConstants.Background2026

local function renderScrim(backgroundTransparency: number)
	return React.createElement("ImageLabel", {
		ZIndex = 2,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = backgroundTransparency,
		BorderSizePixel = 0,
		Image = "",
	})
end

local function renderImage(image: string)
	return React.createElement(Foundation.Image, {
		Image = image,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		ScaleType = Enum.ScaleType.Crop,
	})
end

local function renderGradientFrame(backgroundColor: Color3, yScale: number, zIndex: number, transparency)
	return React.createElement("Frame", {
		ZIndex = zIndex,
		Size = UDim2.fromScale(1, yScale),
		BackgroundColor3 = backgroundColor,
		BorderSizePixel = 0,
	}, {
		Gradient = React.createElement("UIGradient", {
			Rotation = 90,
			Transparency = transparency,
		}),
	})
end

local function renderMobileFade(image: string, mobileFadeColor: Color3)
	return {
		Media = React.createElement(Foundation.Image, {
			Image = image,
			Size = UDim2.fromScale(1, 0.8870657276995305),
			BorderSizePixel = 0,
			ScaleType = Enum.ScaleType.Crop,
			imageStyle = { Color3 = Color3.new(1, 1, 1), Transparency = 0.2 },
			backgroundStyle = { Color3 = Color3.new(0, 0, 0), Transparency = 0 },
		}),
		BottomShadow = renderGradientFrame(
			mobileFadeColor,
			397 / 426,
			2,
			NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2418, 1),
				NumberSequenceKeypoint.new(0.8588, 0),
				NumberSequenceKeypoint.new(1, 0),
			})
		),
		NavCover = renderGradientFrame(
			Color3.new(0, 0, 0),
			271 / 852,
			3,
			NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.3),
				NumberSequenceKeypoint.new(0.2447, 0.3),
				NumberSequenceKeypoint.new(1, 0.817),
			})
		),
	}
end

local function AuthBackgroundContainer(props)
	local flag = Background2026.SCRIM_TRANSPARENCY < 1
	local v = props.showImage == nil or props.showImage
	local mobileFadeColor = if v then props.mobileFadeColor else nil

	local createElement = React.createElement

	local props2 = {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = if v and not mobileFadeColor then 1 else 0,
		BackgroundColor3 = mobileFadeColor or props.fallbackBackgroundColor,
	}
	local children

	if mobileFadeColor then
		children = renderMobileFade(Background2026.IMAGE, mobileFadeColor)
	else
		children = {
			Background = if v then renderImage(Background2026.IMAGE) else nil,
			Scrim = if v and flag then renderScrim(Background2026.SCRIM_TRANSPARENCY) else nil,
		}
	end

	return createElement("Frame", props2, children)
end

return AuthBackgroundContainer