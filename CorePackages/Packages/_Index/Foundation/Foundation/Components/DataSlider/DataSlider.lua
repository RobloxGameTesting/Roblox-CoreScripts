local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)
local InternalSlider = require(Foundation.Components.InternalSlider)
local SliderKnob = require(Foundation.Components.InternalSlider.SliderKnob)
local SliderTrack = require(Foundation.Components.InternalSlider.SliderTrack)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getKnobSize = require(Foundation.Components.Knob.getKnobSize)
local useIconSize = require(Foundation.Utility.useIconSize)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useSliderValue = require(Foundation.Components.InternalSlider.useSliderValue)
local useSliderVariants = require(Foundation.Components.InternalSlider.useSliderVariants)
local useTextSize = require(Foundation.Utility.useTextSize)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local DataSliderAccessory = require(script.Parent.DataSliderAccessory)
local getDataSliderAccessoryForm = require(script.Parent.getDataSliderAccessoryForm)

local IconSize = require(Foundation.Enums.IconSize)

local DataSliderAccessoryPlacement = require(Foundation.Enums.DataSliderAccessoryPlacement)

local InputSize = require(Foundation.Enums.InputSize)

local SliderType = require(Foundation.Enums.SliderType)

local SliderVariant = require(Foundation.Enums.SliderVariant)

local Visibility = require(Foundation.Enums.Visibility)

local function hasContent(p): boolean -- 2 equivalent calls inferred from this helper
	return p ~= nil and (p.text ~= nil or p.icon ~= nil)
end

local v = {
	accessoryPlacement = DataSliderAccessoryPlacement.Bottom,
	range = NumberRange.new(0, 1),
	size = InputSize.Medium,
	width = UDim.new(1, 0),
	isDisabled = false,
	isContained = false,
	knobVisibility = Visibility.Auto,
	testId = "--foundation-data-slider",
}

local function DataSlider(props, ref)
	local result = withDefaults(props, v)
	local isRange = props.type == SliderType.Range
	local accessoryPlacement = result.accessoryPlacement
	local isSides = accessoryPlacement == DataSliderAccessoryPlacement.Sides
	local tokens = useTokens()
	local sliderVariants = useSliderVariants(tokens, result.size, SliderVariant.Standard, false)
	local sliderValue = useSliderValue(props, result.range, result.testId)

	local textSize = useTextSize(
		if isSides and result.leading then result.leading.text else nil,
		tokens.Typography.LabelMedium
	)

	local textSize2 = useTextSize(
		if isSides and result.trailing then result.trailing.text else nil,
		tokens.Typography.LabelMedium
	)
	local iconSize = useIconSize(IconSize.Medium, true)
	local textMinTrackWidth = useScaledValue(200)

	local state, setState = React.useState(nil)

	local state2, setState2 = React.useState(1)

	local leading = if hasContent(result.leading) then result.leading else nil -- inferred equivalent call
	local trailing = if hasContent(result.trailing) then result.trailing else nil -- inferred equivalent call

	local accessories = {}
	local list = { leading, trailing }
	local textSizes = { textSize, textSize2 }
	for i = 1, 2 do
		local item = list[i]
		if item then
			local textSize3 = textSizes[i]
			table.insert(accessories, {
				hasText = item.text ~= nil,
				hasIcon = item.icon ~= nil,
				textWidth = if textSize3 then textSize3.X else nil,
			})
		end
	end

	local dataSliderAccessoryForm
	if state and #accessories > 0 then
		dataSliderAccessoryForm = getDataSliderAccessoryForm({
			width = state / state2,
			textMinTrackWidth = textMinTrackWidth,
			accessoryMinTrackWidth = tokens.Size.Size_3000,
			isSides = isSides,
			gap = tokens.Gap.Small,
			iconWidth = iconSize.X.Offset,
			accessories = accessories,
		})
	else
		dataSliderAccessoryForm = "Text"
	end

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
		if result.onAbsoluteSizeChanged then
			result.onAbsoluteSizeChanged(guiObject)
		end
	end, { result.onAbsoluteSizeChanged })

	local offset = getKnobSize(tokens, result.size).Y.Offset
	local onAbsoluteSizeChanged2 = React.useCallback(function(guiObject)
		if offset > 0 and guiObject.AbsoluteSize.Y > 0 then
			setState2(guiObject.AbsoluteSize.Y / offset)
		end
	end, { offset })

	local renderThumb = React.useCallback(
		function(key: number, p)
			return React.createElement(SliderKnob, {
				size = result.size,
				variant = sliderVariants.knob,
				isVisible = p.isVisible,
				isDragging = p.isDragging,
				testId = `{sliderValue.thumbs[key].testId}--knob`,
			})
		end,
		{ result.size, sliderVariants, sliderValue.thumbs }
	)

	local renderTrack = React.useCallback(
		function(thumbSpan)
			return React.createElement(SliderTrack, {
				bar = sliderVariants.bar,
				fill = sliderVariants.fill,
				isRange = isRange,
				thumbSpan = thumbSpan,
				singleValue = sliderValue.singleValue,
				range = result.range,
				isVertical = false,
				testId = result.testId,
			})
		end,
		{ result.range, result.testId, isRange, sliderValue.singleValue, sliderVariants }
	)

	local slider = React.createElement(InternalSlider, {
		thumbs = sliderValue.thumbs,
		onValueChanged = sliderValue.onValueChanged,
		renderThumb = renderThumb,
		renderTrack = renderTrack,
		range = result.range,
		step = result.step,
		size = result.size,
		isDisabled = result.isDisabled,
		isContained = result.isContained,
		knobVisibility = result.knobVisibility,
		onDragStarted = result.onDragStarted,
		onDragEnded = result.onDragEnded,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged2,
		LayoutOrder = 2,
		testId = `{result.testId}--slider`,
	})

	local leading2
	if leading and dataSliderAccessoryForm ~= "Hidden" then
		leading2 = React.createElement(DataSliderAccessory, {
			text = leading.text,
			icon = if typeof(leading.icon) == "table" then leading.icon.name else leading.icon,
			iconVariant = if typeof(leading.icon) == "table" then leading.icon.variant else nil,
			form = dataSliderAccessoryForm,
			placement = accessoryPlacement,
			position = "Leading",
			isDisabled = result.isDisabled,
			LayoutOrder = 1,
			testId = `{result.testId}--leading`,
		})
	end

	local trailing2
	if trailing and dataSliderAccessoryForm ~= "Hidden" then
		trailing2 = React.createElement(DataSliderAccessory, {
			text = trailing.text,
			icon = if typeof(trailing.icon) == "table" then trailing.icon.name else trailing.icon,
			iconVariant = if typeof(trailing.icon) == "table" then trailing.icon.variant else nil,
			form = dataSliderAccessoryForm,
			placement = accessoryPlacement,
			position = "Trailing",
			isDisabled = result.isDisabled,
			LayoutOrder = 3,
			testId = `{result.testId}--trailing`,
		})
	end

	local flag = result.label ~= nil and result.label ~= "" and accessoryPlacement ~= DataSliderAccessoryPlacement.Top

	local props2 = withCommonProps(result, {
		tag = "col gap-xsmall auto-y",
		Size = UDim2.new(result.width, UDim.new()),
		ref = ref,
	})
	props2.onAbsoluteSizeChanged = onAbsoluteSizeChanged
	return React.createElement(View, props2, {
		Label = if flag
			then React.createElement(View, {
				tag = "size-full-0 auto-y padding-bottom-small",
				GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else nil,
				LayoutOrder = 1,
				testId = `{result.testId}--label-container`,
			}, {
				Text = React.createElement(Text, {
					Text = result.label,
					tag = "size-full-0 auto-y text-title-medium text-align-x-left text-truncate-end content-emphasis",
					testId = `{result.testId}--label`,
				}),
			})
			else nil,

		Track = if isSides
			then React.createElement(
				View,
				{ tag = "row align-y-center gap-small size-full-0 auto-y", LayoutOrder = 2 },
				{
					Leading = leading2,
					Slider = React.createElement(
						View,
						{ tag = "fill auto-y", LayoutOrder = 2 },
						{ Slider = slider }
					),
					Trailing = trailing2,
				}
			)
			else slider,

		Accessories = if not isSides and (leading2 ~= nil or trailing2 ~= nil)
			then React.createElement(View, {
				tag = "row gap-xsmall size-full-0 auto-y",
				LayoutOrder = if accessoryPlacement == DataSliderAccessoryPlacement.Top then 1 else 3,
			}, {
				Leading = leading2,
				Trailing = trailing2,
			})
			else nil,
	})
end

return React.forwardRef(DataSlider)