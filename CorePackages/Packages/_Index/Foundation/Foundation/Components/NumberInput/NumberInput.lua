local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)
local ReactIs = require(parent.ReactIs)
local ReactUtils = require(parent.ReactUtils)

local Components = Foundation.Components
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local InputSize = require(Foundation.Enums.InputSize)

local InputLabelSize = require(Foundation.Enums.InputLabelSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local NumberInputControlsVariant = require(Foundation.Enums.NumberInputControlsVariant)

local ScrubBehavior = require(Foundation.Enums.ScrubBehavior)

local OnChangeCallbackReason = require(Foundation.Enums.OnChangeCallbackReason)

local Flags = require(Foundation.Utility.Flags)
local Icon = require(Components.Icon)
local InputField = require(Components.InputField)
local InternalTextInput = require(Components.InternalTextInput)
local Text = require(Components.Text)
local Types = require(Components.Types)
local View = require(Components.View)
local getBindableValue = require(Foundation.Utility.getBindableValue)
local getInputTextSize = require(Foundation.Utility.getInputTextSize)
local getMultiLineTextHeight = require(Foundation.Utility.getMultiLineTextHeight)
local isBuilderIcon = require(Foundation.Utility.isBuilderIcon)
local joinBindables = require(Foundation.Utility.joinBindables)
local mapBindable = require(Foundation.Utility.mapBindable)
local useIconSize = require(Foundation.Utility.useIconSize)
local useTextInputVariants = require(Components.TextInput.useTextInputVariants)
local useTextSize = require(Foundation.Utility.useTextSize)
local useTokens = require(Foundation.Providers.Style.useTokens)

local NumberInputControls = require(script.Parent.NumberInputControls)
local useNumberInputVariants = require(script.Parent.useNumberInputVariants)

local Constants = require(Foundation.Constants)
local calculateNumberInputValueFromPositions = require(script.Parent.calculateNumberInputValueFromPositions)

local InputFocusBehavior = require(Foundation.Enums.InputFocusBehavior)

local function round(number: number, precision: number?): number -- 7 equivalent calls inferred from this helper
	local v = 10 ^ (precision or 0)
	return math.floor(number * v + 0.5) / v
end

local dict = {
	[ScrubBehavior.On] = 1,
	[ScrubBehavior.Off] = 0,
}

local function defaultFormatAsString(p: number): string
	return tostring(p)
end

local v = {
	variant = InputVariant.Standard,
	size = InputSize.Large,
	minimum = -math.huge,
	maximum = math.huge,
	step = 1,
	precision = 3,
	value = 0,
	formatAsString = defaultFormatAsString,
	isScrubbable = false,
	scrubBehavior = ScrubBehavior.Off,
	hasControls = false,
	testId = "--foundation-number-input",
}

local function NumberInput(props, ref)
	local result = withDefaults(props, v)

	local tokens = useTokens()
	local textInputVariants = useTextInputVariants(tokens, result.size, result.variant)
	local numberInputVariants = useNumberInputVariants(tokens, result.size)
	local controls = numberInputVariants.controls

	local ref2 = React.useRef(nil)

	local textBoxRef = ReactUtils.useComposedRef(ref2, result.textBoxRef)

	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(false)

	local callback = React.useCallback(function()
		return if ref2.current then ref2.current.getIsFocused() else false
	end, {})

	local state, setState = React.useState(false)
	local hasError = result.hasError or state
	local controlsVariant = result.controlsVariant
	local v2 = if result.isScrubbable then ScrubBehavior.On else result.scrubBehavior
	local v3 = v2 and v2 ~= ScrubBehavior.Off

	local entry = dict[v2]
	local callback2 = React.useCallback(function(value: number)
		return math.clamp(value, result.minimum, result.maximum)
	end, { result.minimum, result.maximum })

	local callback3 = React.useCallback(function(p: number, callback)
		return callback(p / result.step) * result.step
	end, { result.step })

	local mappedBindable = React.useMemo(function()
		return mapBindable(result.value, function(p)
			local rounded = round(p, result.precision) -- inferred equivalent call
			local v = round(p + result.step, result.precision) -- inferred equivalent call
			local rounded2 = round(callback3(p, math.ceil), result.precision) -- inferred equivalent call
			if rounded ~= rounded2 then
				v = rounded2
			end
			return callback2(v)
		end)
	end, { result.value, result.step, result.precision, callback2, callback3 })

	local mappedBindable2 = React.useMemo(function()
		return mapBindable(result.value, function(p)
			local rounded = round(p, result.precision) -- inferred equivalent call
			local v = round(p - result.step, result.precision) -- inferred equivalent call
			local rounded2 = round(callback3(p, math.floor), result.precision) -- inferred equivalent call
			if rounded ~= rounded2 then
				v = rounded2
			end
			return callback2(v)
		end)
	end, { result.value, result.step, result.precision, callback2, callback3 })

	local isDisabled = React.useMemo(function()
		return mapBindable(result.value, function(maximum)
			return result.isDisabled or maximum == result.maximum
		end)
	end, { result.isDisabled, result.value, result.maximum })

	local isDisabled2 = React.useMemo(function()
		return mapBindable(result.value, function(minimum)
			return result.isDisabled or minimum == result.minimum
		end)
	end, { result.isDisabled, result.value, result.minimum })

	local callback4 = React.useCallback(function(value: number)
		return round(math.clamp(value, result.minimum, result.maximum), result.precision) -- inferred equivalent call
	end, { result.minimum, result.maximum, result.precision })

	local text, setText = React.useBinding(result.formatAsString(callback4(getBindableValue(result.value))))

	local offset =
		if result.size == InputSize.XSmall then tokens.Gap.Small - tokens.Gap.XSmall / 2 else tokens.Gap.Small

	local fontStyle = textInputVariants.textBox.fontStyle
	local fontSize = fontStyle.FontSize

	local v4 = result.prefix and result.prefix ~= "" or result.suffix and result.suffix ~= ""

	local text2 = if result.prefix then result.prefix .. " " else nil

	local result2 = React.useMemo(function()
		return {
			Font = fontStyle.Font,
			FontSize = math.floor(fontSize),
			LineHeight = fontStyle.LineHeight,
		}
	end, { fontStyle, fontSize })
	local textSize = useTextSize(text2, result2)

	local iconSize = useIconSize(textInputVariants.icon.size, isBuilderIcon(result.leadingIcon))
	local iconSize2 = useIconSize(textInputVariants.icon.size, isBuilderIcon(result.trailingIcon))
	local offset2 = if result.leadingIcon then iconSize.X.Offset else 0
	local offset3 = if result.trailingIcon then iconSize2.X.Offset else 0
	local v5
	if result.size == InputSize.XSmall then
		v5 = tokens.Gap.Small
	elseif result.size == InputSize.Small then
		v5 = tokens.Gap.Medium
	else
		v5 = tokens.Gap.Large
	end
	local v6 = if result.leadingIcon then v5 else 0
	local v7 = if result.trailingIcon then v5 else 0

	local result3 = React.useMemo(
		function()
			return {
				left = UDim.new(0, textInputVariants.container.horizontalPadding.Offset + offset2 + v6),
				right = UDim.new(
					0,
					textInputVariants.container.horizontalPadding.Offset + offset3 + v7
				),
			}
		end,
		{
			textInputVariants.container.horizontalPadding,
			v6,
			v7,
			offset2,
			offset3,
		}
	)

	local padding = React.useMemo(
		function()
			local multiLineTextHeight = getMultiLineTextHeight(fontSize, 1, fontStyle.LineHeight)

			local v = math.round((textInputVariants.container.minHeight - 2 - multiLineTextHeight) * 2) / 2

			return {
				top = UDim.new(0, math.floor(v / 2) + 1),
				bottom = UDim.new(0, math.ceil(v / 2) + 1),
				left = UDim.new(),
				right = UDim.new(),
			}
		end,
		{
			textInputVariants.container.minHeight,
			fontStyle,
			fontSize,
		}
	)

	local width = if result.width then result.width else UDim.new(0, Constants.DEFAULT_NUMBER_INPUT_WIDTH)

	local onFocus = React.useCallback(function()
		if Flags.FoundationNumberInputBetterFormatting then
			setText(tostring(callback4(getBindableValue(result.value))))
		else
			setText(tostring(getBindableValue(result.value)))
		end

		if result.onFocusGained then
			result.onFocusGained()
		end
	end, { result.onFocusGained, result.value, callback4 })

	local callback5 = React.useCallback(function(value: number, p)
		value = callback4(value)
		setText(if callback() then tostring(value) else result.formatAsString(value))
		result.onChanged(value, p)
	end, { result.onChanged, result.formatAsString, callback4, callback })

	local onFocusLost = React.useCallback(function(p)
		setState(false)
		callback5(getBindableValue(result.value), OnChangeCallbackReason.FocusLost)

		if result.onFocusLost then
			result.onFocusLost(p)
		end
	end, { callback5, result.onFocusLost, result.value, callback4 })

	local onChanged = React.useCallback(function(p)
		setText(p)
		if not callback() then
			return
		end
		local number = tonumber(p)

		if result.onTextChanged ~= nil then
			result.onTextChanged(p)
		elseif number == nil then
			setState(true)
			return
		end

		if number ~= nil then
			setState(false)
			result.onChanged(number, OnChangeCallbackReason.Keyboard)
		end
	end, { callback, result.onChanged, result.onTextChanged })

	local onClick = React.useCallback(function()
		if getBindableValue(isDisabled) then
			return
		end
		callback5(getBindableValue(mappedBindable), OnChangeCallbackReason.Activate)
	end, { isDisabled, mappedBindable, callback5 })

	local onClick2 = React.useCallback(function()
		if getBindableValue(isDisabled2) then
			return
		end
		callback5(getBindableValue(mappedBindable2), OnChangeCallbackReason.Activate)
	end, { isDisabled2, mappedBindable2, callback5 })

	local v8 = result.hasControls
		and controlsVariant ~= NumberInputControlsVariant.None
		and controlsVariant ~= NumberInputControlsVariant.Stacked

	local element = if v8
		then React.createElement(NumberInputControls, {
			variant = result.variant,
			size = result.size,
			increment = {
				isDisabled = isDisabled,
				onClick = onClick,
			},
			decrement = {
				isDisabled = isDisabled2,
				onClick = onClick2,
			},
			testId = result.testId,
		})
		else nil

	local udim = React.useMemo(
		function(): UDim
			if v8 then
				return UDim.new(0, controls.width + offset)
			end

			return UDim.new()
		end,
		{
			tokens,
			controlsVariant,
			tokens.Gap.XSmall,
			controls,
			offset,
			v8,
		}
	)

	local callback6 = React.useCallback(function(_, vector2: Vector2)
		local value = result.value
		ref4.current = false
		if value then
			ref3.current = {
				position = vector2.X,
				value = getBindableValue(value),
			}
		end
	end, { result.value })

	local callback7 = React.useCallback(
		function(_, vector2: Vector2)
			if ref3.current then
				if Flags.FoundationNumberInputScrubEndedAlone then
					if not ref4.current then
						ref4.current = true
						if result.onScrubStarted then
							result.onScrubStarted()
						end
					end
				elseif result.onScrubStarted and not ref4.current then
					result.onScrubStarted()
					ref4.current = true
				end

				local numberInputValueFromPositions = calculateNumberInputValueFromPositions(
					ref3.current.value,
					ref3.current.position,
					vector2.X,
					result.step,
					entry
				)
				callback5(numberInputValueFromPositions, OnChangeCallbackReason.Drag)
			end
		end,
		{
			callback5,
			result.step,
			callback4,
			result.onScrubStarted,
			entry,
		}
	)

	local callback8 = React.useCallback(function()
		if ref3.current then
			ref3.current = nil
			if result.onScrubEnded and ref4.current then
				result.onScrubEnded()
			end
		end
		ref4.current = false
	end, { result.onScrubEnded })

	local fgStyle = textInputVariants.container.fgStyle
	local bgStyle = textInputVariants.container.bgStyle
	local color3 = if bgStyle and bgStyle.Color3 then bgStyle.Color3 else tokens.Color.Shift.Shift_100.Color3
	local transparency =
		if fgStyle and fgStyle.Transparency then fgStyle.Transparency else tokens.Color.None.Transparency
	local transparency2 =
		if bgStyle and bgStyle.Transparency then bgStyle.Transparency else tokens.Color.None.Transparency

	local flag = math.abs(result.maximum) < math.huge and math.abs(result.minimum) < math.huge
	local numberSequence = React.useMemo(function()
		return NumberSequence.new({
			NumberSequenceKeypoint.new(0, transparency),
			NumberSequenceKeypoint.new(0.499, transparency),
			NumberSequenceKeypoint.new(0.5, transparency2),
			NumberSequenceKeypoint.new(1, transparency2),
		})
	end, { transparency, transparency2 })

	local offset4 = React.useMemo(
		function()
			return mapBindable(result.value, function(p): Vector2
				local v = 0
				if p and flag then
					local result4 = callback2(p)
					if result.maximum == result.minimum then
						v = 1
					else
						v = (result4 - result.minimum) / (result.maximum - result.minimum)
					end
				end

				if v <= 0 then
					return Vector2.new(-1, 0)
				end

				if v >= 1 then
					return Vector2.new(1, 0)
				end

				return Vector2.new(v - 0.5, 0)
			end)
		end,
		{
			result.value,
			callback2,
			result.maximum,
			result.minimum,
			flag,
		}
	)

	React.useEffect(function()
		if not callback() and not ReactIs.isBinding(result.value) then
			setText(result.formatAsString(callback4(result.value)))
		end
	end, { result.value, result.formatAsString, callback4, callback })

	return React.createElement(
		InputField,
		withCommonProps(result, {
			width = width,
			ref = ref,
			hasError = hasError,
			label = result.label,
			size = getInputTextSize(result.size),
			isRequired = result.isRequired,
			isDisabled = result.isDisabled,
			hint = result.hint,
			textBoxRef = textBoxRef,
			input = function(ref)
				local v = v8 and element
				local input = React.createElement(InternalTextInput, {
					inputRef = result.inputRef,
					text = joinBindables({
						text = text,
						value = result.value,
					}, function(p)
						if callback() then
							return p.text
						end
						return result.formatAsString(callback4(p.value))
					end),

					hasError = hasError,
					variant = result.variant,
					size = result.size,
					Selectable = result.Selectable,
					NextSelectionUp = result.NextSelectionUp,
					NextSelectionDown = result.NextSelectionDown,
					NextSelectionLeft = result.NextSelectionLeft,
					NextSelectionRight = result.NextSelectionRight,
					horizontalPadding = {
						left = textInputVariants.container.horizontalPadding,
						right = textInputVariants.container.horizontalPadding,
						innerLeft = if textSize and textSize.X > 0 then UDim.new(0, textSize.X) else nil,
					},

					focusBehavior = props.focusBehavior,
					onChanged = onChanged,
					onFocusLost = onFocusLost,
					onFocus = onFocus,
					onDragStarted = if v3 then callback6 else nil,
					onDrag = if v3 then callback7 else nil,
					onDragEnded = if v3 then callback8 else nil,
					onReturnPressed = result.onReturnPressed,
					ref = ref,
					backgroundGradient = if v3 and flag
						then React.createElement("UIGradient", {
							Color = ColorSequence.new(color3),
							Transparency = numberSequence,
							Offset = offset4,
						})
						else nil,

					trailingElement = if result.trailingIcon
						then React.createElement(
							View,
							{ tag = "row align-y-center size-0-full auto-x" },
							React.createElement(Icon, {
								name = result.trailingIcon,
								style = textInputVariants.icon.style,
								size = textInputVariants.icon.size,
							})
						)
						else nil,

					leadingElement = if result.leadingIcon
						then React.createElement(
							View,
							{ tag = "row align-y-center size-0-full auto-x" },
							React.createElement(Icon, {
								name = result.leadingIcon,
								style = textInputVariants.icon.style,
								size = textInputVariants.icon.size,
							})
						)
						else nil,

					isDisabled = result.isDisabled,
					LayoutOrder = if v then 0 else nil,
					testId = `{result.testId}--field`,
				})

				local units = if v4
					then React.createElement(Text, {
						tag = "text-align-x-left text-align-y-center content-muted",
						fontStyle = textInputVariants.textBox.fontStyle,
						Size = UDim2.new(1, -(result3.left.Offset + result3.right.Offset), 1, 0),
						Position = UDim2.fromOffset(result3.left.Offset, 0),
						Text = text:map(function(value)
							return `{if result.prefix then result.prefix .. " " else ""}<font transparency="1">{value}</font>{if result.suffix then " " .. result.suffix else ""}`
						end),
						RichText = true,
						ClipsDescendants = true,
						padding = padding,
						testId = `{result.testId}--units`,
					})
					else nil

				local inputField = React.createElement(View, { tag = "size-full-0 auto-y" }, {
					Input = input,
					Units = units,
				})

				return React.createElement(View, {
					Size = UDim2.new(width.Scale - udim.Scale, width.Offset - udim.Offset, 0, 0),
					tag = "row align-y-center auto-y",
					layout = {
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, offset),
						SortOrder = Enum.SortOrder.LayoutOrder,
					},
				}, {
					InputField = inputField,
					Controls = if v then element else nil,
				})
			end,
		})
	)
end

return React.memo(React.forwardRef(NumberInput))