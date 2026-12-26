local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local React = require(parent.React)

local BackgroundGradient = require(script.Parent.BackgroundGradient)
local BackgroundImage = require(script.Parent.BackgroundImage)

local FFlagAXBackgroundImageOnLoaded = require(parent.AvatarExperienceFlags).FFlagAXBackgroundImageOnLoaded

local function BackgroundLayers(props)
	local children = {}
	for i, backgroundLayer in props.backgroundLayers do
		local zIndex = (props.ZIndex or 0) - (#props.backgroundLayers - i)
		if backgroundLayer.type == "GradientBackground" then
			children[`GradientBackground_{i}`] = React.createElement(BackgroundGradient, {
				colorSequence = backgroundLayer.colorSequence,
				cornerRadius = props.cornerRadius,
				offset = backgroundLayer.offset,
				rotation = backgroundLayer.rotation,
				transparency = backgroundLayer.transparency,
				ZIndex = zIndex,
				tag = backgroundLayer.tag,
			})
		elseif backgroundLayer.type == "ImageBackground" then
			children[`ImageBackground_{i}`] = React.createElement(BackgroundImage, {
				anchorPoint = backgroundLayer.anchorPoint,
				color = backgroundLayer.color,
				cornerRadius = props.cornerRadius,
				position = backgroundLayer.position,
				resourceIdentifier = backgroundLayer.resourceIdentifier,
				transparency = backgroundLayer.transparency,
				ZIndex = zIndex,
				tag = backgroundLayer.tag,
				scaleType = props.imageScaleType,
				onLoaded = if FFlagAXBackgroundImageOnLoaded then props.onImageLoaded else nil,
			})
		end
	end
	return React.createElement(React.Fragment, nil, children)
end

return BackgroundLayers