local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent

local Roact = require(parent4.Roact)
local Cryo = require(parent4.Cryo)
local t = require(parent4.t)

local makeAppSlider = require(parent.makeAppSlider)
local SliderTextInput = require(parent.SliderTextInput)
local withStyle = require(parent3.Core.Style.withStyle)
local validateStyle = require(parent2.Style.Validator.validateStyle)

local function wrapStyleAndRef(p)
	return Roact.forwardRef(function(p2, forwardedRef)
		return withStyle(function(style)
			local joined = Cryo.Dictionary.join(p2, {
				style = style,
				forwardedRef = forwardedRef,
			})

			return Roact.createElement(p, joined)
		end)
	end)
end

local function makeAppOneKnobSlider(p)
	local extended = Roact.PureComponent:extend("OneKnobAppSliderFor" .. p)
	local appSlider = makeAppSlider(p, false)

	extended.validateProps = t.strictInterface({
		value = t.number,

		min = t.number,

		max = t.number,

		onValueChanged = t.callback,

		onDragStart = t.optional(t.callback),

		onDragEnd = t.optional(t.callback),

		stepInterval = t.optional(t.numberPositive),

		textInputEnabled = t.optional(t.boolean),

		isDisabled = t.optional(t.boolean),

		width = t.optional(t.UDim),

		position = t.optional(t.UDim2),

		anchorPoint = t.optional(t.Vector2),

		layoutOrder = t.optional(t.integer),

		forwardedRef = t.optional(t.table),

		NextSelectionUp = t.optional(t.table),

		NextSelectionDown = t.optional(t.table),

		customTrack = t.optional(t.table),
		customKnobColorLower = t.optional(t.Color3),
		customPressedKnobShadowTransparencyLower = t.optional(t.number),
		customKnobHeight = t.optional(t.number),
		customKnobBorderSize = t.optional(t.number),
		customKnobBorderColor = t.optional(t.Color3),

		style = validateStyle,
		containerRef = t.optional(t.table),
	})

	extended.defaultProps = {
		stepInterval = 1,
		width = UDim.new(1, 0),
		textInputEnabled = false,
	}

	function extended:render()
		local props = self.props

		local props2 = {
			value = props.value,
			min = props.min,
			max = props.max,
			stepInterval = props.stepInterval,
			isDisabled = props.isDisabled,
			onValueChanged = props.onValueChanged,
			onDragStartLower = props.onDragStart,
			onDragEnd = props.onDragEnd,
			style = props.style,
			forwardedRef = props.forwardedRef,
			NextSelectionUp = props.NextSelectionUp,
			NextSelectionDown = props.NextSelectionDown,
			customTrack = props.customTrack,
			customKnobHeight = props.customKnobHeight,
			customKnobBorderColor = props.customKnobBorderColor,
			customKnobBorderSize = props.customKnobBorderSize,
			customKnobColorLower = props.customKnobColorLower,
			customPressedKnobShadowTransparencyLower = props.customPressedKnobShadowTransparencyLower,
			containerRef = props.containerRef,
		}

		if not props.textInputEnabled then
			props2.width = props.width
			props2.position = props.position
			props2.anchorPoint = props.anchorPoint
			props2.layoutOrder = props.layoutOrder
			return Roact.createElement(appSlider, props2)
		end
		props2.width = UDim.new(1, -68)
		return Roact.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.new(props.width.Scale, props.width.Offset, 0, 44),
			AnchorPoint = props.anchorPoint,
			LayoutOrder = props.layoutOrder,
			Position = props.position,
		}, {
			Slider = Roact.createElement(appSlider, props2),
			TextInput = Roact.createElement(SliderTextInput, {
				position = UDim2.new(1, 0, 0.5, 0),
				anchorPoint = Vector2.new(1, 0.5),
				value = props.value,
				min = props.min,
				max = props.max,
				disabled = props.isDisabled,
				stepInterval = props.stepInterval,
				onValueChanged = props.onValueChanged,
			}),
		})
	end

	return wrapStyleAndRef(extended)
end

return makeAppOneKnobSlider