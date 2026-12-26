local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local colorGradientCircle = require(parent.AvatarExperienceCommon).Components.ColorGradientCircle

local useSemanticTokens = require(AvatarExperienceControlBar.Hooks.useSemanticTokens)
local useHoverBinding = require(AvatarExperienceControlBar.Hooks.useHoverBinding)

local stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None }

local function getHoverTransparency(flag): number
	return if flag then 0 else 0.2
end

local function ColorItem(props, ref)
	local semanticTokens = useSemanticTokens()
	local hoverBinding, v = useHoverBinding()
	local size = if props.size then props.size else semanticTokens.defaultIconContainerSize
	local size2 = if props.colorSize then props.colorSize else size

	return React.createElement(Foundation.View, {
		ref = ref,
		LayoutOrder = props.LayoutOrder,
		stateLayer = stateLayer,
		onStateChanged = if props.disabled then nil else v,
		onActivated = props.onActivated,
		AutomaticSize = Enum.AutomaticSize.XY,
		disabled = props.disabled,
		selection = { Selectable = props.Selectable or false },
	}, {
		HoverHandler = React.createElement(Foundation.View, {
			Size = UDim2.fromOffset(size, size),
			GroupTransparency = hoverBinding:map(getHoverTransparency),
			backgroundStyle = hoverBinding:map(function(value)
				if value then
					return semanticTokens.hoverIconBackgroundStyle
				end
				if props.isActive then
					return semanticTokens.activeIconBackgroundStyle
				end
				return {
					Color3 = semanticTokens.hoverIconBackgroundStyle.Color3,
					Transparency = 1,
				}
			end),
			tag = "padding-small radius-circle clip auto-xy",
		}, {
			ColorGradientCircle = React.createElement(colorGradientCircle, {
				Colors = props.colors,
				Size = UDim2.fromOffset(size2, size2),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
			}),
		}),
	})
end

return React.forwardRef(ColorItem)