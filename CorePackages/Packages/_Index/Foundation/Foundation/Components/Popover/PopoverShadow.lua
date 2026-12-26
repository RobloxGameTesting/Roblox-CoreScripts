local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local Flags = require(Foundation.Utility.Flags)
local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local SHADOW_IMAGE = Constants.SHADOW_IMAGE
local shadowSize = if Flags.FoundationPluginShadowSize then Constants.PLUGIN_SHADOW_SIZE else Constants.SHADOW_SIZE

local function PopoverShadow(props)
	local tokens = useTokens()

	if Flags.FoundationPluginShadowSize then
		return (React.createElement(
			View,
			{
				Size = props.contentSize:map(function(udim: UDim2)
					return udim + UDim2.fromOffset(shadowSize, shadowSize)
				end),
				Position = props.position,
				ZIndex = props.ZIndex,
				Transparency = 1,
				tag = { [props.radiusTag] = true },
				testId = props.testId,
			},
			React.createElement("UIShadow", {
				Offset = UDim2.fromOffset(0, 2),
				Transparency = 0.92,
				BlurRadius = UDim.new(0, 4),
				Color = tokens.Color.Extended.Black.Black_100.Color3,
				ZIndex = -1,
				Spread = UDim2.fromOffset(-1, -1),
			})
		))
	end
	return (React.createElement(Image, {
		AnchorPoint = props.AnchorPoint,
		Image = SHADOW_IMAGE,
		Size = props.contentSize:map(function(udim: UDim2)
			return udim + UDim2.fromOffset(shadowSize, shadowSize)
		end),
		Position = props.position,
		ZIndex = props.ZIndex,
		slice = {
			center = Rect.new(shadowSize, shadowSize, shadowSize + 1, shadowSize + 1),
		},
		imageStyle = tokens.Color.Extended.Black.Black_20,
		testId = props.testId,
	}))
end

return PopoverShadow