local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local BrickColorPicker = require(Foundation.Components.ColorPicker.BrickColorPicker)
local ColorInputMode = require(Foundation.Enums.ColorInputMode)
local ColorInputs = require(Foundation.Components.ColorPicker.ColorInputs)
local ColorSlider = require(Foundation.Components.ColorPicker.ColorSlider)
local ColorSliderType = require(Foundation.Enums.ColorSliderType)
local SVPicker = require(Foundation.Components.ColorPicker.SVPicker)
local ComponentsColorSlider = require(Foundation.Components.ColorSlider)
local View = require(Foundation.Components.View)

local Flags = require(Foundation.Utility.Flags)
local colorUtils = require(Foundation.Components.ColorPicker.colorUtils)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Types = require(Foundation.Components.Types)

local v = {
	initialAlpha = 1,
	initialMode = ColorInputMode.RGB,
	testId = "--foundation-color-picker",
}

local function resolveInitialHSV(initialColor) -- 1 equivalent call inferred from this helper
	if type(initialColor) == "table" then
		return initialColor.H / 360, (initialColor.S or 100) / 100, (initialColor.V or 100) / 100
	end
	return initialColor:ToHSV()
end

local function ColorPicker(props)
	local availableModes = props.availableModes
		or { ColorInputMode.RGB, ColorInputMode.HSV, ColorInputMode.Hex, ColorInputMode.Brick }

	local result = withDefaults(props, v)
	local tokens = useTokens()
	local color3 = tokens.Color.Extended.Magenta.Magenta_700.Color3

	local initialColor = result.initialColor or color3

	local color, setColor = React.useBinding(initialColor)
	local initialHSV, v2, v3 = resolveInitialHSV(initialColor) -- inferred equivalent call
	local hue, setHue = React.useBinding(initialHSV)
	local saturation, setSaturation = React.useBinding(v2)
	local state, setState = React.useBinding(v3)
	local alpha, setAlpha = React.useBinding(result.initialAlpha or 1)
	local mode, setMode = React.useState(result.initialMode or ColorInputMode.RGB)

	local mapped = color:map(colorUtils.toColor3)

	local colorMapped = color:map(function(value)
		return not colorUtils.isPartialHSV(value)
	end)

	local ref = React.useRef(false)

	React.useEffect(function()
		local initialMode = result.initialMode

		if initialMode then
			local found = false
			for _, availableMode in availableModes do
				if availableMode == initialMode then
					found = true
					break
				end
			end

			if not found then
				warn(`ColorPicker: initialMode {initialMode} is not in availableModes. Using first available mode.`)
				setMode(availableModes[1])
			end
		end
	end, { result.initialMode })

	local callback = React.useCallback(function(color: Color3, p)
		setColor(color)
		result.onColorChanged(color, p)
	end, { result.onColorChanged })

	local onValueChanged = React.useCallback(function(p)
		setAlpha(p)
		if result.onAlphaChanged then
			result.onAlphaChanged(p)
		end
	end, { result.onAlphaChanged })

	local onBrickColorChanged = React.useCallback(function(p)
		callback(p.Color, p)
	end, { callback })

	local hasOnAlphaChanged = result.onAlphaChanged ~= nil

	local callback2 = React.useCallback(function(p)
		callback(p, nil)
	end, { callback })

	local callback3 = React.useCallback(
		colorUtils.createHSVUpdateHandler(
			setHue,
			setSaturation,
			setState,
			callback2,
			ref
		),
		{ callback2, setHue, setSaturation, setState, setColor }
	)

	local onColorChanged = React.useCallback(
		colorUtils.createColorInputChangeHandler(
			callback2,
			ref,
			setHue,
			setSaturation,
			setState
		),
		{ callback2, ref, setHue, setSaturation, setState }
	)

	React.useEffect(function()
		local hue, saturation, value = mapped:getValue():ToHSV()
		setHue(hue)
		setSaturation(saturation)
		setState(value)
	end, {})

	return React.createElement(
		View,
		withCommonProps(result, { tag = "col gap-small size-full-0 auto-y padding-small" }),
		{
			ColorInputs = React.createElement(ColorInputs, {
				color = color,
				alpha = alpha,
				onColorChanged = onColorChanged,
				onAlphaChanged = if hasOnAlphaChanged then onValueChanged else nil,
				mode = mode,
				onModeChanged = setMode,
				availableModes = availableModes,
				LayoutOrder = 1,
				testId = `{result.testId}--input`,
			}),

			BrickPicker = if mode == ColorInputMode.Brick
				then React.createElement(BrickColorPicker, {
					selectedColor = mapped,
					onBrickColorChanged = onBrickColorChanged,
					LayoutOrder = 2,
					testId = `{result.testId}--brick-picker`,
				})
				else nil,

			SVPickerContainer = if mode ~= ColorInputMode.Brick
				then React.createElement(View, {
					Size = UDim2.new(1, 0, 0, 156),
					LayoutOrder = 2,
				}, {
					SVPicker = React.createElement(SVPicker, {
						hue = hue,
						saturation = saturation,
						value = state,
						onChanged = function(a, b)
							callback3(hue:getValue(), a, b)
						end,
						onDragStarted = result.onDragStarted,
						onDragEnded = result.onDragEnded,
						showSelectionKnob = colorMapped:getValue(),
						testId = `{result.testId}--sv-picker`,
					}),
				})
				else nil,

			HueSlider = if mode ~= ColorInputMode.Brick
				then (if Flags.FoundationColorPickerSliderRebuild then React.createElement(ComponentsColorSlider, {
					type = ColorSliderType.Hue,
					value = hue,
					onValueChanged = function(p)
						callback3(p, saturation:getValue(), state:getValue())
					end,
					onDragStarted = result.onDragStarted,
					onDragEnded = result.onDragEnded,
					LayoutOrder = 3,
					testId = `{result.testId}--hue-slider`,
				}) else React.createElement(ColorSlider, {
					sliderType = ColorSliderType.Hue,
					value = hue,
					onValueChanged = function(p)
						callback3(p, saturation:getValue(), state:getValue())
					end,
					onDragStarted = result.onDragStarted,
					onDragEnded = result.onDragEnded,
					LayoutOrder = 3,
					testId = `{result.testId}--hue-slider`,
				}))
				else nil,

			AlphaSlider = if hasOnAlphaChanged
				then (if Flags.FoundationColorPickerSliderRebuild then React.createElement(ComponentsColorSlider, {
					type = ColorSliderType.Alpha,
					value = alpha,
					baseColor = mapped,
					onValueChanged = onValueChanged,
					onDragStarted = result.onDragStarted,
					onDragEnded = result.onDragEnded,
					LayoutOrder = 4,
					testId = `{result.testId}--alpha-slider`,
				}) else React.createElement(ColorSlider, {
					sliderType = ColorSliderType.Alpha,
					value = alpha,
					baseColor = mapped,
					onValueChanged = onValueChanged,
					onDragStarted = result.onDragStarted,
					onDragEnded = result.onDragEnded,
					LayoutOrder = 4,
					testId = `{result.testId}--alpha-slider`,
				}))
				else nil,
		}
	)
end

return ColorPicker