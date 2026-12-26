local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local generateColorSequence = require(script.Parent.Utils.generateColorSequence)

local defineFastFlag = game:DefineFastFlag("AXColorGradientRenderFlatWithJustOneColor", false)

local function ColorGradientCircle(props)
	local tokens = useTokens()

	return React.createElement("Frame", {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 0,
	}, {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.5, 0) }),
		UIGradient = if defineFastFlag and #props.Colors == 1
			then React.createElement(Foundation.View, {
				tag = "size-full-full radius-circle",
				backgroundStyle = {
					Color3 = props.Colors[1],
					Transparency = 0,
				},
			})
			else React.createElement("UIGradient", {
				Rotation = props.Rotation or 45,
				Color = generateColorSequence(props.Colors),
				Transparency = props.Transparency or NumberSequence.new(0),
				Offset = props.Offset or Vector2.new(0, 0),
			}),
		UIStroke = if props.hasBorder
			then React.createElement("UIStroke", {
				Thickness = 2,
				Color = tokens.Color.System.Contrast.Color3,
			})
			else nil,
	})
end

return ColorGradientCircle