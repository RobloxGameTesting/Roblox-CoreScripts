local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Constants = require(Foundation.Constants)

local Components = Foundation.Components
local InternalInput = require(Components.InternalInput)
local Text = require(Components.Text)
local Types = require(Components.Types)
local useUncontrolledState = require(Components.InternalInput.useUncontrolledState)

local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local useCheckboxVariants = require(script.Parent.useCheckboxVariants)

local InputSize = require(Foundation.Enums.InputSize)

local InputPlacement = require(Foundation.Enums.InputPlacement)

local useInputGroupDefaults = require(Components.InternalInputGroup.useInputGroupDefaults)

local v = {
	size = InputSize.Medium,
	placement = InputPlacement.Start,
	Selectable = true,
	testId = "--foundation-checkbox",
}

local function Checkbox(p, ref)
	local inputGroupDefaults = useInputGroupDefaults(p, v)

	local tokens = useTokens()
	local checkboxVariants = useCheckboxVariants(tokens, inputGroupDefaults.size)

	local isChecked, onActivated = useUncontrolledState(inputGroupDefaults.isChecked, inputGroupDefaults.onActivated)
	local isIndeterminate = inputGroupDefaults.isIndeterminate or false

	return React.createElement(
		InternalInput,
		withCommonProps(inputGroupDefaults, {
			isChecked = isChecked,
			isIndeterminate = isIndeterminate,
			isDisabled = inputGroupDefaults.isDisabled,
			onActivated = onActivated,
			label = {
				text = inputGroupDefaults.label,
				position = Constants.INPUT_PLACEMENT_TO_LABEL_ALIGNMENT[inputGroupDefaults.placement],
				hint = inputGroupDefaults.hint,
			},
			customVariantProps = checkboxVariants.input,
			size = inputGroupDefaults.size,
			Selectable = inputGroupDefaults.Selectable,
			NextSelectionUp = inputGroupDefaults.NextSelectionUp,
			NextSelectionDown = inputGroupDefaults.NextSelectionDown,
			NextSelectionLeft = inputGroupDefaults.NextSelectionLeft,
			NextSelectionRight = inputGroupDefaults.NextSelectionRight,
			ref = ref,
		}),
		{
			Checkmark = if isChecked or isIndeterminate
				then React.createElement(Text, {
					Text = if isIndeterminate then BuilderIcons.Icon.Minus else BuilderIcons.Icon.Check,
					fontStyle = { Font = BuilderIcons.Font[BuilderIcons.IconVariant.Filled] },
					TextScaled = true,
					tag = checkboxVariants.checkmark.tag,
					testId = `{inputGroupDefaults.testId}--checkmark`,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Checkbox))