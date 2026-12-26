local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local InputLabel = Foundation.InputLabel
local View = Foundation.View
local IconSize = Foundation.Enums.IconSize
local ControlState = Foundation.Enums.ControlState
local InputLabelSize = Foundation.Enums.InputLabelSize
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useTokens = Foundation.Hooks.useTokens

local function createButtons(items, localization, onSelected, setDescription, defaultValue: string?)
	local tokens = useTokens()
	local children = {}
	local state, setState = React.useState(defaultValue or "")
	for k, item in pairs(items) do
		local state2, onHover = React.useState(false)

		local onActivated = React.useCallback(function()
			setState(item.value)
			onSelected(item.value, item.text)
			if setDescription then
				setDescription(localization[item.value])
			end
			onHover(true)
		end, { onSelected, setDescription, onHover })

		local onStateChanged = React.useCallback(function(p)
			if p == ControlState.Hover or p == ControlState.Pressed then
				onHover(true)
			else
				onHover(false)
			end
		end, { onHover, onActivated })

		table.insert(
			children,
			React.createElement(
				View,
				{ tag = "auto-xy col gap-xsmall padding-bottom-xsmall" },
				{
					ButtonContainer = React.createElement(View, {
						tag = "size-full-0 auto-y radius-medium row flex-between",
						onStateChanged = onStateChanged,
						onActivated = onActivated,
					}, {
						UIPadding = React.createElement("UIPadding", {
							PaddingLeft = UDim.new(0, 4),
							PaddingRight = UDim.new(0, 4),
							PaddingTop = UDim.new(0, 10),
							PaddingBottom = UDim.new(0, 10),
						}),
						Button = React.createElement(InputLabel, {
							Text = item.text,
							textStyle = if state2 then tokens.Color.Content.Emphasis else tokens.Color.Content.Default,
							onActivated = onActivated,
							onHover = onHover,
							size = InputLabelSize.Medium,
						}),
						Icon = if item.value == state
							then React.createElement(Icon, {
								name = "icons/status/success_small",
								size = IconSize.Small,
							})
							else nil,
					}),

					Divider = React.createElement(View, {
						tag = "size-full-0 auto-y",
						stroke = {
							Thickness = 0.5,
							Color = tokens.Color.Content.Default.Color3,

							Transparency = next(items, k) ~= nil and tokens.Color.Content.Default.Transparency or 1,
						},
					}),
				}
			)
		)
	end

	return children
end

local function ButtonList(props)
	local result = React.useMemo(function()
		return Cryo.Dictionary.map(props.options, function(option)
			return option.localizationKey, option.value
		end)
	end)

	local result2 = React.useMemo(function()
		return Cryo.Dictionary.map(props.options, function(option)
			return option.descriptionLocalizationKey, option.value
		end)
	end)

	local localization = useLocalization(result)
	local localization2 = useLocalization(result2)

	local items = React.useMemo(function()
		return Cryo.List.map(props.options, function(option)
			return {
				text = localization[option.value] or "",
				value = option.value,
			}
		end)
	end, { props.options, localization })

	local buttons = createButtons(items, localization2, props.onSelected, props.setDescription, props.defaultValue)

	return React.createElement(View, { tag = "size-full col" }, { buttons })
end

return ButtonList