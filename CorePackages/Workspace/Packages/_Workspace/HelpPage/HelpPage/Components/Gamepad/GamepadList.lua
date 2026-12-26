local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ConfigTypes = require(Package.Configs.ConfigTypes)
local Constants = require(Package.Constants)
local ActionText = require(Package.Components.Common.ActionText)
local ControlActionRow = require(Package.Components.Common.ControlActionRow)

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local Enums = Foundation.Enums
local useTokens = Foundation.Hooks.useTokens
local ExtraKeysEnum = require(Package.Enums.ExtraKeysEnum)
local FFlagHelpPageCCL = require(Package.Flags.FFlagHelpPageCCL)
local useLocalizedLabels = require(Package.Hooks.useLocalizedLabels)

local memo = React.memo(function(p)
	local localizedLabels = useLocalizedLabels({ action = p.action })

	return React.createElement(Text, {
		Text = localizedLabels.action,
		tag = "auto-xy text-title-large text-align-x-center text-align-y-center",
	})
end)

local memo2 = React.memo(function(props)
	local tokens = useTokens()
	local style = if props.isDisabled
		then {
			Color3 = tokens.Color.Content.Default.Color3,
			Transparency = 0.5,
		}
		else nil

	local names = React.useMemo(function()
		local result = {}

		for _, button in ipairs(props.buttons) do
			if button ~= ExtraKeysEnum.TouchPad then
				local v
				if props.isSpatial then
					v = Constants.HELP_PAGE.GAMEPAD_ICON_MAP_SPATIAL[button]
				elseif Constants.HELP_PAGE.GAMEPAD_PLAYSTATION_PLATFORMS[props.platform] then
					v = if props.platform == Enum.Platform.PS5 and Constants.HELP_PAGE.GAMEPAD_ICON_MAP_PLAYSTATION_5[button] ~= nil
						then Constants.HELP_PAGE.GAMEPAD_ICON_MAP_PLAYSTATION_5[button]
						else Constants.HELP_PAGE.GAMEPAD_ICON_MAP_PLAYSTATION[button]
				else
					v = Constants.HELP_PAGE.GAMEPAD_ICON_MAP_XBOX[button]
				end

				result[button] = v
			elseif Constants.HELP_PAGE.GAMEPAD_PLAYSTATION_PLATFORMS[props.platform] then
				if
					props.platform == Enum.Platform.PS5
					and Constants.HELP_PAGE.GAMEPAD_ICON_MAP_PLAYSTATION_5[button] ~= nil
				then
					result[button] = Constants.HELP_PAGE.GAMEPAD_ICON_MAP_PLAYSTATION_5[button]
				else
					result[button] = Constants.HELP_PAGE.GAMEPAD_ICON_MAP_PLAYSTATION[button]
				end
			end
		end

		return result
	end, { props.buttons, props.isSpatial, props.platform })

	local children = React.useMemo(function()
		local children = {}

		if props.addBlankIcon and props.layoutOrderReversed then
			table.insert(
				children,
				React.createElement(View, {
					Size = UDim2.fromOffset(tokens.Size.Size_600, tokens.Size.Size_600),
					BackgroundTransparency = 1,
					LayoutOrder = -1,
					key = "BlankIconBefore",
				})
			)
		end

		for k, name in names do
			table.insert(
				children,
				React.createElement(View, {
					tag = "align-x-center align-y-center auto-xy",
					LayoutOrder = Constants.HELP_PAGE.GAMEPAD_LAYOUT_ORDER[k],
					key = Constants.HELP_PAGE.GAMEPAD_LAYOUT_ORDER[k],
				}, {
					Icon = React.createElement(Icon, {
						name = name,
						size = Enums.IconSize.Large,
						style = style,
						testId = props.testId,
					}),
				})
			)
		end

		return children
	end, {
		names,
		props.addBlankIcon,
		props.layoutOrderReversed,
		style,
		props.testId,
		tokens.Size.Size_600,
	})
	local sum = #props.buttons + (props.addBlankIcon and props.layoutOrderReversed and 1 or 0)
	local xOffset = tokens.Size.Size_600 * sum + tokens.Gap.XSmall * (sum - 1)

	return React.createElement(View, {
		tag = {
			["row align-x-center align-y-center gap-xsmall auto-xy"] = not FFlagHelpPageCCL,
			["row align-x-right align-y-center gap-xsmall auto-y"] = FFlagHelpPageCCL and not props.layoutOrderReversed,
			["row align-x-left align-y-center gap-xsmall auto-y"] = FFlagHelpPageCCL and props.layoutOrderReversed,
		},
		Size = if FFlagHelpPageCCL then UDim2.fromOffset(xOffset, 0) else nil,
		LayoutOrder = props.LayoutOrder,
		testId = props.testId .. "Container",
	}, children)
end)

local memo3 = React.memo(function(props)
	local tokens = useTokens()
	local layoutOrder = if props.layoutOrderReversed then 1 else 2
	local sum = #props.buttons + (props.addBlankIcon and props.layoutOrderReversed and 1 or 0)
	local iconWidth = tokens.Size.Size_600 * sum + tokens.Gap.XSmall * (sum - 1)
	local isDisabled = true
	for _, actionLabel in ipairs(props.actionLabels) do
		if not actionLabel.disabled then
			isDisabled = false
			break
		end
	end

	return React.createElement(ControlActionRow, {
		actionLabels = props.actionLabels,
		layoutOrderReversed = props.layoutOrderReversed,
		layoutOrder = props.layoutOrder,
		iconWidth = iconWidth,
		testId = "GamepadActionText-" .. props.testId,
		icon = React.createElement(memo2, {
			buttons = props.buttons,
			platform = props.platform,
			addBlankIcon = props.addBlankIcon,
			layoutOrderReversed = props.layoutOrderReversed,
			isSpatial = props.isSpatial,
			isDisabled = isDisabled,
			testId = "GamepadActionIcon-" .. props.testId,
			LayoutOrder = layoutOrder,
		}),
	})
end)

local memo4 = React.memo(function(props)
	local children, children2, children3 = React.useMemo(
		function()
			local children = {}
			local children2 = {}
			local children3 = {}

			for testId, control in props.controls do
				if not control.gamepadInput then
					continue
				end

				local gamepadInput = control.gamepadInput
				local input = gamepadInput.input

				if input == nil then
					if props.isSpatial then
						input = gamepadInput.spatialGamepadInput
					elseif Constants.HELP_PAGE.GAMEPAD_PLAYSTATION_PLATFORMS[props.platform] then
						input = gamepadInput.playstationInput
					else
						input = gamepadInput.xboxInput
					end
				end

				if input ~= nil and #input > 0 then
					local layoutOrder = Constants.HELP_PAGE.GAMEPAD_LAYOUT_ORDER[input[1]]

					if props.layoutOrderReversed then
						layoutOrder = -layoutOrder
					end

					if FFlagHelpPageCCL then
						table.insert(
							children3,
							React.createElement(memo3, {
								actionLabels = control.actionLabels or {
									{ label = control.label },
								},
								buttons = input,
								platform = props.platform,
								layoutOrder = layoutOrder,
								layoutOrderReversed = props.layoutOrderReversed,
								addBlankIcon = props.addBlankIcon,
								isSpatial = props.isSpatial,
								testId = testId,
								key = "ActionRow-" .. testId,
							})
						)
					else
						table.insert(
							children,
							React.createElement(View, {
								tag = "col align-y-center size-0-1000 auto-x",
								LayoutOrder = layoutOrder,
								key = "Text-" .. testId,
							}, {
								ActionText = React.createElement(memo, {
									action = control.label,
									testId = "GamepadActionText-" .. testId,
								}),
							})
						)

						table.insert(
							children2,
							React.createElement(View, {
								tag = "col align-y-center size-0-1000 auto-x",
								LayoutOrder = layoutOrder,
								key = "Icon-" .. testId,
							}, {
								IconContainer = React.createElement(memo2, {
									buttons = input,
									platform = props.platform,
									addBlankIcon = props.addBlankIcon,
									layoutOrderReversed = props.layoutOrderReversed,
									isSpatial = props.isSpatial,
									testId = "GamepadActionIcon-" .. testId,
								}),
							})
						)
					end
				end
			end

			return children, children2, children3
		end,
		{
			props.controls,
			props.platform,
			props.addBlankIcon,
			props.layoutOrderReversed,
			props.isSpatial,
		}
	)

	if FFlagHelpPageCCL then
		return React.createElement(
			View,
			{ tag = "col gap-small size-full-0 auto-y" },
			children3
		)
	end

	return React.createElement(
		View,
		{ tag = "row gap-small auto-xy" },
		{
			TextCol = React.createElement(View, {
				tag = {
					["col align-x-right auto-xy"] = not props.layoutOrderReversed,
					["col align-x-left auto-xy"] = props.layoutOrderReversed,
				},
				LayoutOrder = if props.layoutOrderReversed then 3 else 1,
			}, children),
			IconCol = React.createElement(
				View,
				{ tag = "col auto-xy", LayoutOrder = 2 },
				children2
			),
		}
	)
end)

return React.memo(memo4)