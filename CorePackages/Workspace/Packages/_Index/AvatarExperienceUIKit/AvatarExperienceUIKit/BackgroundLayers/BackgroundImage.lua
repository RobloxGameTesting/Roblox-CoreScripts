local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local Dash = require(parent.Dash)
local connectImageLoaded = require(script.Parent.connectImageLoaded)

local FFlagAXBackgroundImageOnLoaded = require(parent.AvatarExperienceFlags).FFlagAXBackgroundImageOnLoaded

local v = {
	anchorPoint = Vector2.new(0.5, 0.5),
	color = Color3.fromRGB(255, 255, 255),
	position = UDim2.fromScale(0.5, 0.5),
	resourceIdentifier = "",
	scaleType = Enum.ScaleType.Fit,
}

local function BackgroundImage(props)
	props = Dash.join(v, props)
	local callback
	if FFlagAXBackgroundImageOnLoaded then
		local onLoaded = props.onLoaded
		local resourceIdentifier = props.resourceIdentifier

		local ref = React.useRef(nil)
		callback = React.useCallback(function(p)
			if ref.current then
				ref.current:Disconnect()
				ref.current = nil
			end
			if not p or not onLoaded or resourceIdentifier == "" then
				return
			end
			ref.current = connectImageLoaded(p, onLoaded)
		end, { onLoaded, resourceIdentifier })
	end

	return React.createElement("ImageLabel", {
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Image = props.resourceIdentifier,
		ImageColor3 = props.color,
		ImageTransparency = props.transparency,
		ScaleType = props.scaleType,
		Size = UDim2.fromScale(1, 1),
		ZIndex = props.ZIndex,
		[React.Tag] = props.tag,
		ref = if FFlagAXBackgroundImageOnLoaded and props.onLoaded then callback else nil,
	}, {
		CornerRadius = React.createElement("UICorner", { CornerRadius = props.cornerRadius }),
	})
end

return BackgroundImage