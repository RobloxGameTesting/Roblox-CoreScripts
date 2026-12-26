local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Constants = require(Foundation.Constants)

local Components = Foundation.Components
local InternalInput = require(Components.InternalInput)
local Types = require(Components.Types)
local View = require(Components.View)

local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local useRadioGroupItemVariants = require(script.Parent.useRadioGroupItemVariants)

local InputSize = require(Foundation.Enums.InputSize)

local InputPlacement = require(Foundation.Enums.InputPlacement)

local useInputGroupDefaults = require(Foundation.Components.InternalInputGroup.useInputGroupDefaults)
local useRadioGroup = require(script.Parent.Parent.useRadioGroup)

local v = {
	size = InputSize.Medium,
	isDisabled = false,
	placement = InputPlacement.Start,
}

local function RadioGroupItem(p, ref)
	local inputGroupDefaults = useInputGroupDefaults(p, v)
	local isDisabled = inputGroupDefaults.isDisabled
	local radioGroup = useRadioGroup()

	local isChecked = radioGroup.value == inputGroupDefaults.value
	local label = inputGroupDefaults.label or inputGroupDefaults.value

	local tokens = useTokens()

	local onActivated = React.useCallback(function()
		radioGroup.onValueChanged(inputGroupDefaults.value)
	end, { isDisabled, inputGroupDefaults.value, radioGroup.onValueChanged })

	local radioGroupItemVariants = useRadioGroupItemVariants(tokens, inputGroupDefaults.size)

	inputGroupDefaults.testId = `{radioGroup.testId}--item-{inputGroupDefaults.value}`

	return React.createElement(
		InternalInput,
		withCommonProps(inputGroupDefaults, {
			isChecked = isChecked,
			isDisabled = isDisabled,
			onActivated = onActivated,
			label = {
				text = label,
				position = Constants.INPUT_PLACEMENT_TO_LABEL_ALIGNMENT[inputGroupDefaults.placement],
				hint = inputGroupDefaults.hint,
			},
			customVariantProps = radioGroupItemVariants.input,
			size = inputGroupDefaults.size,
			Selectable = radioGroup.Selectable,
			ref = ref,
		}),
		{
			Center = if isChecked
				then React.createElement(View, {
					tag = radioGroupItemVariants.checkmark.tag,
					backgroundStyle = radioGroupItemVariants.checkmark.style,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(RadioGroupItem))