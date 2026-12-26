local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Motion = require(parent.Motion)
local useMotion = Motion.useMotion

local Dash = require(parent.Dash)
local React = require(parent.React)

local Components = Foundation.Components
local InputLabel = require(Components.InputLabel)
local Types = require(Components.Types)
local View = require(Components.View)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local InputHint = require(script.Parent.InputHint)
local useInputMotionStates = require(script.Parent.useInputMotionStates)
local useInputVariants = require(script.Parent.useInputVariants)

local getInputTextSize = require(Foundation.Utility.getInputTextSize)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Constants = require(Foundation.Constants)

local InputSize = require(Foundation.Enums.InputSize)

local CursorType = require(Foundation.Enums.CursorType)

local Tokens = require(Foundation.Providers.Style.Tokens)

local v = {
	size = InputSize.Medium,
	Selectable = true,
	testId = "--foundation-internal-input",
}

local function InternalInput(input, ref)
	local result = withDefaults(input, v)

	local text = result.label.text
	local position = result.label.position or Enum.HorizontalAlignment.Right
	local v2 = if typeof(text) == "string" then #text > 0 else text ~= nil

	local tokens = useTokens()

	local isChecked = result.isChecked or result.isIndeterminate

	local inputVariants = useInputVariants(tokens, result.size, position)

	local result2 = React.useMemo(function()
		return {
			radius = result.customVariantProps.cursorRadius or UDim.new(0, 0),
			offset = tokens.Size.Size_200,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens, v2, result.customVariantProps.cursorRadius })

	local inputMotionStates = useInputMotionStates(tokens, result.customVariantProps.colors)

	local motion, fn = useMotion(inputMotionStates.Default)

	React.useEffect(function()
		if isChecked then
			fn(inputMotionStates.Checked)
		else
			fn(inputMotionStates.Default)
		end
	end, { isChecked, inputMotionStates })

	local onActivated = React.useCallback(function()
		if result.isDisabled then
			return
		end
		result.onActivated(not result.isChecked)
	end, { result.isDisabled, result.isChecked, result.onActivated })

	local selection = {
		Selectable = not result.isDisabled and result.Selectable,
		NextSelectionUp = result.NextSelectionUp,
		NextSelectionDown = result.NextSelectionDown,
		NextSelectionLeft = result.NextSelectionLeft,
		NextSelectionRight = result.NextSelectionRight,
	}

	local v3 = {
		Active = not result.isDisabled,
		GroupTransparency = if result.isDisabled then Constants.DISABLED_TRANSPARENCY else 0,
		onActivated = onActivated,
		stateLayer = { affordance = StateLayerAffordance.None },
		selection = if v2 then { Selectable = false } else selection,
		cursor = if v2 then nil else result2,
		isDisabled = result.isDisabled,
		ref = ref,
	}

	local thickness
	if result.customVariantProps.stroke and result.customVariantProps.stroke.thickness ~= nil then
		thickness = result.customVariantProps.stroke.thickness
	else
		thickness = inputVariants.input.stroke.thickness
	end

	local stateLayer = React.useMemo(function()
		return { affordance = StateLayerAffordance.None, inset = nil, mode = nil }
	end, {})

	local props = {
		tag = result.customVariantProps.tag,
		Size = result.customVariantProps.size - UDim2.fromOffset(thickness, thickness),
		backgroundStyle = motion.backgroundStyle,

		onActivated = onActivated,
		stateLayer = stateLayer,
		stroke = {
			Color = motion.strokeStyle:map(function(value)
				return value.Color3
			end),
			Transparency = motion.strokeStyle:map(function(value)
				if result.isDisabled and not v2 then
					return Constants.DISABLED_TRANSPARENCY
				end
				return value.Transparency
			end),

			Thickness = thickness,
			BorderStrokePosition = Enum.BorderStrokePosition.Inner,
		},
		selection = selection,
		cursor = if v2 then result2 else nil,

		LayoutOrder = if v2 then (if position == Enum.HorizontalAlignment.Left then 1 else -1) else nil,
		testId = `{result.testId}--container`,
	}

	if not v2 then
		return React.createElement(
			View,
			withCommonProps(result, Dash.union(v3, props)),
			result.children
		)
	end

	local v4 = {
		tag = inputVariants.container.tag,

		padding = {
			top = inputVariants.container.padding,
			bottom = inputVariants.container.padding,
			left = if position == Enum.HorizontalAlignment.Right then inputVariants.container.padding else nil,
			right = if position == Enum.HorizontalAlignment.Left then inputVariants.container.padding else nil,
		},
	}

	local inputLabel
	if typeof(text) == "string" then
		inputLabel = React.createElement(InputLabel, {
			Text = text,
			textStyle = motion.labelStyle,
			size = getInputTextSize(result.size),
			testId = `{result.testId}--label`,
		})
	else
		inputLabel = text
	end

	return React.createElement(View, withCommonProps(result, Dash.union(v4, v3)), {
		Input = React.createElement(View, props, result.children),
		InputLabel = if result.label.hint ~= nil and result.label.hint ~= ""
			then React.createElement(
				View,
				{ tag = "col gap-xxsmall auto-xy" },
				{
					InputLabel = inputLabel,
					Hint = React.createElement(InputHint, {
						text = result.label.hint,
						size = getInputTextSize(result.size),
						testId = `{result.testId}--hint`,
						LayoutOrder = 2,
					}),
				}
			)
			else inputLabel,
	})
end

return React.memo(React.forwardRef(InternalInput))