local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local Dash = require(parent.Dash)
local React = require(parent.React)

local Types = require(Foundation.Components.Types)

local Dropdown = require(Foundation.Components.Dropdown)
local NumberInput = require(Foundation.Components.NumberInput)
local TextInput = require(Foundation.Components.TextInput)
local View = require(Foundation.Components.View)

local ColorInputMode = require(Foundation.Enums.ColorInputMode)

local InputSize = require(Foundation.Enums.InputSize)
local NumberInputControlsVariant = require(Foundation.Enums.NumberInputControlsVariant)

local colorInputUtils = require(Foundation.Components.ColorPicker.colorInputUtils)
local colorUtils = require(Foundation.Components.ColorPicker.colorUtils)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Tokens = require(Foundation.Providers.Style.Tokens)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function createNumberInputElement(props, controlsVariant, p)
	local value = props.value:getValue()

	if value == nil then
		return React.createElement(
			NumberInput,
			Dash.join({
				value = -1,
				onChanged = function(p: number)
					if p ~= -1 then
						props.handler(p, props.component)
					end
				end,
				controlsVariant = controlsVariant,
				minimum = props.minimum or 0,
				maximum = props.maximum or 255,
				step = props.step or 1,
				precision = props.precision or 0,
				formatAsString = function(_: number): string
					return ""
				end,
			}, p)
		)
	end

	return React.createElement(
		NumberInput,
		Dash.join({
			value = value,
			onChanged = function(p: number)
				props.handler(p, props.component)
			end,
			controlsVariant = controlsVariant,
			minimum = props.minimum or 0,
			maximum = props.maximum or 255,
			step = props.step or 1,
			precision = props.precision or 0,
		}, p)
	)
end

local function renderInput(_, props, layoutOrder: number, text: string, testId: string?)
	local v = text == props.key:lower() and "" or `-{props.key:lower()}`
	local v2 = {
		size = InputSize.XSmall,
		label = "",
		width = UDim.new(1, 0),
		LayoutOrder = layoutOrder,
		testId = `{testId}-{text}{v}`,
	}

	if props.key == ColorInputMode.Hex then
		return React.createElement(View, {
			tag = "grow-1 size-0-full",
			LayoutOrder = layoutOrder,
		}, {
			Input = React.createElement(TextInput, {
				text = props.value:getValue(),
				onChanged = function(p: string)
					props.handler(p, props.component)
				end,
				placeholder = props.placeholder or "#000000",
				size = InputSize.XSmall,
				label = "",
				width = UDim.new(1, 0),
				testId = `{testId}-{text}`,
			}),
		})
	end

	return React.createElement(View, {
		tag = "grow-1 size-0-full",
		LayoutOrder = layoutOrder,
	}, {
		Input = createNumberInputElement(props, NumberInputControlsVariant.None, v2),
	})
end

local v = { alpha = React.createBinding(1) }

local function ColorInputs(props)
	local availableModes = props.availableModes
		or { ColorInputMode.RGB, ColorInputMode.HSV, ColorInputMode.Hex, ColorInputMode.Brick }

	local result = withDefaults(props, v)
	local tokens = useTokens()
	local mode = result.mode or ColorInputMode.RGB
	local color = result.color
	local alpha = result.alpha

	local callback = React.useCallback(function(p)
		if result.onColorChanged then
			result.onColorChanged(p)
		end
	end, { result.onColorChanged })

	local onAlphaChanged = result.onAlphaChanged
	local hasOnAlphaChanged = result.onAlphaChanged ~= nil

	local mapped = color:map(function(value)
		if colorUtils.isPartialHSV(value) then
			return { r = nil, g = nil, b = nil }
		end
		local color = colorUtils.toColor3(value)
		return {
			r = math.round(color.R * 255),
			g = math.round(color.G * 255),
			b = math.round(color.B * 255),
		}
	end)

	local colorMapped = color:map(function(data)
		if type(data) == "table" then
			return { h = data.H, s = data.S, v = data.V }
		end
		local hue, saturation, value = data:ToHSV()
		return {
			h = math.round(hue * 360),
			s = math.round(saturation * 100),
			v = math.round(value * 100),
		}
	end)

	local mapped2 = mapped:map(function(data): string
		if data.r ~= nil and data.g ~= nil and data.b ~= nil then
			return string.format("#%02X%02X%02X", data.r, data.g, data.b)
		end
		return ""
	end)

	local callback2 = React.useCallback(function(value: number, key: string?)
		local clamped = math.clamp(value, 0, 255)

		local clone = table.clone(mapped:getValue())
		clone[key] = clamped

		if clone.r == nil or clone.g == nil or clone.b == nil then
			return
		end

		local color = Color3.fromRGB(clone.r, clone.g, clone.b)
		callback(color)
	end, { mapped, callback })

	local callback3 = React.useCallback(function(p: number)
		if onAlphaChanged then
			onAlphaChanged(p)
		end
	end, { onAlphaChanged })

	local callback4 = React.useCallback(function(value: number, key: string?)
		local clone = table.clone(colorMapped:getValue())

		if clone[key] == nil and value == 0 then
			return
		end
		local clamped = math.clamp(value, 0, if key == "h" then 360 else 100)
		clone[key] = clamped

		local color = Color3.fromHSV(clone.h / 360, (clone.s or 100) / 100, (clone.v or 100) / 100)
		callback(color)
	end, { colorMapped, callback })

	local callback5 = React.useCallback(function(text: string)
		local text2 = text:gsub("#", ""):upper()

		if text2:match("^%x%x%x%x%x%x$") then
			local red = tonumber(text2:sub(1, 2), 16)
			local green = tonumber(text2:sub(3, 4), 16)
			local blue = tonumber(text2:sub(5, 6), 16)

			if red and green and blue then
				local color = Color3.fromRGB(red, green, blue)
				callback(color)
			end
		end
	end, { callback })

	local items = React.useMemo(function()
		local list = {
			{ id = ColorInputMode.RGB, text = ColorInputMode.RGB },
			{ id = ColorInputMode.HSV, text = ColorInputMode.HSV },
			{ id = ColorInputMode.Hex, text = ColorInputMode.Hex },
			{ id = ColorInputMode.Brick, text = ColorInputMode.Brick },
		}

		if hasOnAlphaChanged then
			table.insert(list, 2, { id = ColorInputMode.RGBA, text = ColorInputMode.RGBA })
		end

		if not availableModes then
			return list
		end

		local result = {}

		for _, item in list do
			local id = item.id
			for _, availableMode in availableModes do
				local v = id == availableMode
					or id == ColorInputMode.RGBA and availableMode == ColorInputMode.RGB and hasOnAlphaChanged

				if v then
					table.insert(result, item)
					break
				end
			end
		end

		return result
	end, { hasOnAlphaChanged })

	React.useEffect(function()
		if mode == ColorInputMode.RGBA and not hasOnAlphaChanged and result.onModeChanged then
			result.onModeChanged(ColorInputMode.RGB)
		end
	end, { mode, hasOnAlphaChanged })

	local function fn()
		if mode == ColorInputMode.Brick then
			return {
				BrickColorName = React.createElement(
					View,
					{ tag = "grow-1 size-0-full", LayoutOrder = 1 },
					{
						Input = React.createElement(TextInput, {
							text = BrickColor.new(color:getValue()).Name,
							onChanged = function() end,
							isDisabled = true,
							size = InputSize.XSmall,
							label = "",
							width = UDim.new(1, 0),
							testId = `{result.testId}-brick-name`,
						}),
					}
				),
			}
		end

		local inputConfigs = colorInputUtils.createInputConfigs(
			mapped,
			colorMapped,
			mapped2,
			alpha,
			callback2,
			callback4,
			callback5,
			callback3,
			tokens
		)
		local inputConfig = inputConfigs[mode]
		if not inputConfig then
			return nil
		end
		local inputs = {}
		for i, props in ipairs(inputConfig) do
			inputs[props.key .. "Input"] = renderInput(tokens, props, i, mode:lower(), result.testId)
		end
		return inputs
	end
	return React.createElement(
		View,
		withCommonProps(result, { tag = "row gap-xsmall size-full-600" }),
		Dash.join(
			{
				ModeDropdown = if #items > 1
					then React.createElement(Dropdown.Root, {
						items = items,
						value = mode,
						onItemChanged = function(p)
							if result.onModeChanged then
								result.onModeChanged(p)
							end
						end,
						size = InputSize.XSmall,
						label = "",
						width = UDim.new(0, tokens.Size.Size_1600),
						testId = `{result.testId}--mode-dropdown`,
					})
					else nil,
			},
			fn()
		)
	)
end

return ColorInputs