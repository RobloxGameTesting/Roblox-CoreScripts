local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)

local useSemanticTokens = require(AvatarExperienceControlBar.Hooks.useSemanticTokens)
local useLocalization = Localization.Hooks.useLocalization
local useHoverBinding = require(AvatarExperienceControlBar.Hooks.useHoverBinding)

local isBuilderIcon = Foundation.Utility.isBuilderIcon

local FFlagAXMigrateBuilderIcons = require(parent.AvatarExperienceFlags).FFlagAXMigrateBuilderIcons
local FFlagAXResetAvatarButton = require(parent.AvatarExperienceFlags).FFlagAXResetAvatarButton

local forwardRef = React.forwardRef(function(props, ref)
	local semanticTokens = useSemanticTokens()
	local hoverBinding, onStateChanged = useHoverBinding()

	local radius = if props.radius then props.radius else semanticTokens.defaultIconTextButtonRadius

	local localization = useLocalization({ text = props.localizedTextKey })

	local text = if localization.text then localization.text else props.text
	local iconSize = if props.iconSize then props.iconSize else semanticTokens.defaultIconSize

	local builderIcon = FFlagAXMigrateBuilderIcons and isBuilderIcon(props.icon)

	return React.createElement(Foundation.View, {
		onActivated = props.onActivated,
		isDisabled = props.disabled,
		tag = "auto-xy size-full-0 clip row gap-xsmall items-center",
		ref = ref,
		onStateChanged = onStateChanged,
		GroupTransparency = if FFlagAXResetAvatarButton
			then (if props.disabled then semanticTokens.contentDisabledTransparency else semanticTokens.contentForegroundStyle.Transparency)
			else nil,

		backgroundStyle = hoverBinding:map(function(value)
			return {
				Color3 = semanticTokens.hoverIconBackgroundStyle.Color3,
				Transparency = if value then semanticTokens.hoverIconBackgroundStyle.Transparency else 1,
			}
		end),
		cornerRadius = UDim.new(0, radius),
		padding = {
			left = UDim.new(0, semanticTokens.textButtonPaddingLeft),
			right = UDim.new(0, semanticTokens.textButtonPaddingRight),
			top = UDim.new(0, semanticTokens.textButtonPaddingY),
			bottom = UDim.new(0, semanticTokens.textButtonPaddingY),
		},
		Visible = props.Visible,
		LayoutOrder = props.LayoutOrder,
	}, {
		Icon = React.createElement(
			Foundation.View,
			{
				Size = UDim2.new(
					0,
					semanticTokens.iconTextButtonIconContainerSize,
					0,
					semanticTokens.iconTextButtonIconContainerSize
				),
				tag = if FFlagAXMigrateBuilderIcons
					then { ["radius-circle"] = true, ["row align-x-center align-y-center"] = builderIcon }
					else "radius-circle",
			},
			{
				IconImage = if builderIcon
					then React.createElement(Foundation.Icon, {
						tag = "position-center-center anchor-center-center",
						name = props.icon,
						size = iconSize,
						style = semanticTokens.contentForegroundStyle,
					})
					else React.createElement(Foundation.Image, {
						tag = "position-center-center anchor-center-center",
						Image = props.icon,
						Size = UDim2.new(0, iconSize, 0, iconSize),
						imageStyle = semanticTokens.contentForegroundStyle,
					}),
			}
		),
		Text = React.createElement(Foundation.Text, {
			Text = text,
			tag = "auto-xy text-title-medium content-emphasis",
		}),
	})
end)

return forwardRef