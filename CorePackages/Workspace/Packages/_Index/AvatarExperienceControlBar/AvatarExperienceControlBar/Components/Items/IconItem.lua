local AvatarExperienceControlBar = script:FindFirstAncestor("AvatarExperienceControlBar")

local parent = AvatarExperienceControlBar.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ReactOtter = require(parent.ReactOtter)
local Tooltip = require(AvatarExperienceControlBar.Components.Tooltip)
local ControlBarTypes = require(AvatarExperienceControlBar.ControlBarTypes)
local FFlagAXAddToolTipToIconItemMenu = require(parent.AvatarExperienceFlags).FFlagAXAddToolTipToIconItemMenu
local FFlagAXMigrateBuilderIcons = require(parent.AvatarExperienceFlags).FFlagAXMigrateBuilderIcons

local isBuilderIcon = Foundation.Utility.isBuilderIcon
local IconVariant = Foundation.Enums.IconVariant

local useSemanticTokens = require(AvatarExperienceControlBar.Hooks.useSemanticTokens)
local useHoverBinding = require(AvatarExperienceControlBar.Hooks.useHoverBinding)

local x = if FFlagAXMigrateBuilderIcons then Foundation.Enums.IconName.X else "icons/navigation/close"
local options = {
	dampingRatio = 1,
	frequency = 5,
}

local function IconItem(props, ref)
	local semanticTokens = useSemanticTokens()
	local hoverBinding, onStateChanged = useHoverBinding()

	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)

	local isActive = props.isActive or false

	local size = if props.size then props.size else semanticTokens.defaultIconContainerSize
	local iconSize = if props.iconSize
		then props.iconSize
		elseif FFlagAXMigrateBuilderIcons then semanticTokens.defaultLegacyIconSize
		else semanticTokens.defaultIconSize
	local v = if props.activeIcon then props.activeIcon else x

	local variant
	if FFlagAXMigrateBuilderIcons then
		variant = if props.activeIconVariant then props.activeIconVariant else IconVariant.Regular
	end

	local iconSize2 = if props.activeIconSize
		then props.activeIconSize
		elseif v == x then semanticTokens.closeIconSize
		else iconSize

	React.useEffect(function()
		if props.animate then
			fn(ReactOtter.spring(if isActive then 1 else 0, options))
		else
			fn((ReactOtter.instant(if isActive then 1 else 0)))
		end
	end, { isActive, props.animate })

	if FFlagAXAddToolTipToIconItemMenu then
		return React.createElement(Foundation.View, {
			Size = UDim2.new(0, size, 0, size),
			LayoutOrder = props.LayoutOrder,
			tag = "row align-x-center align-y-center",
		}, {
			TooltipIconItem = React.createElement(
				Tooltip,
				props.toolTipConfig,
				React.createElement(Foundation.View, {
					Size = UDim2.new(0, size, 0, size),
					onStateChanged = onStateChanged,
					stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
					tag = "radius-circle",
					onActivated = props.onActivated,
					disabled = props.disabled,
					ref = ref,
					LayoutOrder = props.LayoutOrder,
				}, {
					Icon = React.createElement(
						Foundation.View,
						{
							Size = UDim2.fromScale(1, 1),
							Visible = not (props.isActive and not props.animate),
							backgroundStyle = if props.disabled
								then nil
								else hoverBinding:map(function(value)
									return {
										Color3 = semanticTokens.hoverIconBackgroundStyle.Color3,
										Transparency =
											if value then semanticTokens.hoverIconBackgroundStyle.Transparency else 1,
									}
								end),
							tag = if FFlagAXMigrateBuilderIcons
								then {
									["radius-circle position-center-center anchor-center-center clip"] = true,
									["row align-x-center align-y-center"] = isBuilderIcon(props.icon),
								}
								else "radius-circle position-center-center anchor-center-center clip",
						},
						{
							IconImage = if FFlagAXMigrateBuilderIcons and isBuilderIcon(props.icon)
								then React.createElement(Foundation.Icon, {
									name = props.icon,
									size = animatedBinding:map(function(value: number)
										return math.round((1 - value) * iconSize)
									end),

									variant = if props.iconVariant then props.iconVariant else IconVariant.Regular,
									style = {
										Color3 = semanticTokens.contentForegroundStyle.Color3,
										Transparency = if props.disabled
											then semanticTokens.contentDisabledTransparency
											else semanticTokens.contentForegroundStyle.Transparency,
									},
									tag = "position-center-center anchor-center-center content-emphasis",
								})
								else React.createElement(Foundation.Image, {
									Image = props.icon,
									Size = animatedBinding:map(function(value: number): UDim2
										local rounded = math.round((1 - value) * iconSize)
										return UDim2.fromOffset(rounded, rounded)
									end),
									imageStyle = {
										Color3 = semanticTokens.contentForegroundStyle.Color3,
										Transparency = if props.disabled
											then semanticTokens.contentDisabledTransparency
											else semanticTokens.contentForegroundStyle.Transparency,
									},
									tag = "position-center-center anchor-center-center content-emphasis",
								}),
						}
					),
					ActiveIcon = if isActive or props.animate
						then React.createElement(
							Foundation.View,
							{
								Size = UDim2.fromScale(1, 1),
								GroupTransparency = animatedBinding:map(function(value: number)
									return 1 - value
								end),
								backgroundStyle = if props.disabled
									then nil
									else hoverBinding:map(function(value)
										if value then
											return semanticTokens.hoverIconBackgroundStyle
										end
										return semanticTokens.activeIconBackgroundStyle
									end),
								tag = if FFlagAXMigrateBuilderIcons
									then {
										["radius-circle position-center-center anchor-center-center clip"] = true,
										["row align-x-center align-y-center"] = isBuilderIcon(v),
									}
									else "radius-circle position-center-center anchor-center-center clip",
							},
							{
								ActiveIconImage = if FFlagAXMigrateBuilderIcons and isBuilderIcon(v)
									then React.createElement(Foundation.Icon, {
										name = v,
										size = animatedBinding:map(function(value: number)
											return math.round(value * iconSize)
										end),

										variant = variant,
										style = {
											Color3 = semanticTokens.contentForegroundStyle.Color3,
											Transparency = if props.disabled
												then semanticTokens.contentDisabledTransparency
												else semanticTokens.contentForegroundStyle.Transparency,
										},
										tag = "size-full-full position-center-center anchor-center-center content-emphasis",
									})
									else React.createElement(Foundation.Image, {
										Image = v,
										Size = animatedBinding:map(function(value: number): UDim2
											local rounded = math.round(value * iconSize2)
											return UDim2.fromOffset(rounded, rounded)
										end),
										tag = "position-center-center anchor-center-center clip content-emphasis",
									}),
							}
						)
						else nil,
				})
			),
		})
	end

	return React.createElement(Foundation.View, {
		Size = UDim2.new(0, size, 0, size),
		onStateChanged = onStateChanged,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		tag = "radius-circle",
		onActivated = props.onActivated,
		disabled = props.disabled,
		ref = ref,
		LayoutOrder = props.LayoutOrder,
	}, {
		Icon = React.createElement(
			Foundation.View,
			{
				Size = UDim2.fromScale(1, 1),
				Visible = not (props.isActive and not props.animate),
				backgroundStyle = if props.disabled
					then nil
					else hoverBinding:map(function(value)
						return {
							Color3 = semanticTokens.hoverIconBackgroundStyle.Color3,
							Transparency = if value then semanticTokens.hoverIconBackgroundStyle.Transparency else 1,
						}
					end),
				tag = if FFlagAXMigrateBuilderIcons
					then {
						["radius-circle position-center-center anchor-center-center clip"] = true,
						["row align-x-center align-y-center"] = isBuilderIcon(props.icon),
					}
					else "radius-circle position-center-center anchor-center-center clip",
			},
			{
				IconImage = if FFlagAXMigrateBuilderIcons and isBuilderIcon(props.icon)
					then React.createElement(Foundation.Icon, {
						name = props.icon,
						size = animatedBinding:map(function(value: number)
							return math.round((1 - value) * iconSize)
						end),

						variant = if props.iconVariant then props.iconVariant else IconVariant.Regular,
						style = {
							Color3 = semanticTokens.contentForegroundStyle.Color3,
							Transparency = if props.disabled
								then semanticTokens.contentDisabledTransparency
								else semanticTokens.contentForegroundStyle.Transparency,
						},
						tag = "position-center-center anchor-center-center content-emphasis",
					})
					else React.createElement(Foundation.Image, {
						Image = props.icon,
						Size = animatedBinding:map(function(value: number): UDim2
							local rounded = math.round((1 - value) * iconSize)
							return UDim2.fromOffset(rounded, rounded)
						end),
						imageStyle = {
							Color3 = semanticTokens.contentForegroundStyle.Color3,
							Transparency = if props.disabled
								then semanticTokens.contentDisabledTransparency
								else semanticTokens.contentForegroundStyle.Transparency,
						},
						tag = "position-center-center anchor-center-center content-emphasis",
					}),
			}
		),
		ActiveIcon = if isActive or props.animate
			then React.createElement(
				Foundation.View,
				{
					Size = UDim2.fromScale(1, 1),
					GroupTransparency = animatedBinding:map(function(value: number)
						return 1 - value
					end),
					backgroundStyle = if props.disabled
						then nil
						else hoverBinding:map(function(value)
							if value then
								return semanticTokens.hoverIconBackgroundStyle
							end
							return semanticTokens.activeIconBackgroundStyle
						end),
					tag = if FFlagAXMigrateBuilderIcons
						then {
							["radius-circle position-center-center anchor-center-center clip"] = true,
							["row align-x-center align-y-center"] = isBuilderIcon(v),
						}
						else "radius-circle position-center-center anchor-center-center clip",
				},
				{
					ActiveIconImage = if FFlagAXMigrateBuilderIcons and isBuilderIcon(v)
						then React.createElement(Foundation.Icon, {
							name = v,
							size = animatedBinding:map(function(value: number)
								return math.round((1 - value) * iconSize)
							end),

							variant = variant,
							tag = "position-center-center anchor-center-center clip content-emphasis",
						})
						else React.createElement(Foundation.Image, {
							Image = v,
							Size = animatedBinding:map(function(value: number): UDim2
								local rounded = math.round(value * iconSize2)
								return UDim2.fromOffset(rounded, rounded)
							end),
							tag = "position-center-center anchor-center-center clip content-emphasis",
						}),
				}
			)
			else nil,
	})
end

return React.forwardRef(IconItem)