local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local useSemanticTokens = require(AvatarExperienceControlBar.Hooks.useSemanticTokens)
local useLocalization = Localization.Hooks.useLocalization
local useHoverBinding = require(AvatarExperienceControlBar.Hooks.useHoverBinding)

local ColorItem = require(AvatarExperienceControlBar.Components.Items.ColorItem)

local forwardRef = React.forwardRef(function(props, ref)
	local semanticTokens = useSemanticTokens()
	local hoverBinding, onStateChanged = useHoverBinding()

	local radius = if props.radius then props.radius else semanticTokens.defaultIconTextButtonRadius

	local localization = useLocalization({ text = props.localizedTextKey })

	local text = if localization.text then localization.text else props.text
	return React.createElement(Foundation.View, {
		onActivated = props.onActivated,
		isDisabled = props.disabled,
		tag = "auto-xy size-full-0 clip row gap-xsmall items-center",
		ref = ref,
		onStateChanged = onStateChanged,
		backgroundStyle = hoverBinding:map(function(value)
			return {
				Color3 = semanticTokens.hoverIconBackgroundStyle.Color3,
				Transparency = if value then semanticTokens.hoverIconBackgroundStyle.Transparency else 1,
			}
		end),
		padding = {
			left = UDim.new(0, semanticTokens.textButtonPaddingLeft),
			right = UDim.new(0, semanticTokens.textButtonPaddingRight),
			top = UDim.new(0, semanticTokens.textButtonPaddingY),
			bottom = UDim.new(0, semanticTokens.textButtonPaddingY),
		},
		cornerRadius = UDim.new(0, radius),
		Visible = props.Visible,
		LayoutOrder = props.LayoutOrder,
	}, {
		Color = React.createElement(ColorItem, {
			colors = props.colors,
			size = props.size,
			colorSize = props.colorSize,
			disabled = true,
			onActivated = props.onActivated,
			Selectable = false,
		}),
		Text = React.createElement(Foundation.Text, {
			Text = text,
			tag = "auto-xy text-title-medium content-emphasis",
		}),
	})
end)

return forwardRef