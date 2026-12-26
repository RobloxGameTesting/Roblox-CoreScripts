local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)
local Dash = require(parent.Dash)

local v = {
	offset = Vector2.new(),
	rotation = 90,
	transparency = NumberSequence.new(0),
}

local function BackgroundGradient(props)
	props = Dash.join(v, props)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
		ZIndex = props.ZIndex,
		[React.Tag] = props.tag,
	}, {
		CornerRadius = React.createElement("UICorner", { CornerRadius = props.cornerRadius }),
		UIGradient = React.createElement("UIGradient", {
			Color = props.colorSequence,
			Offset = props.offset,
			Rotation = props.rotation,
			Transparency = props.transparency,
		}),
	})
end

return BackgroundGradient