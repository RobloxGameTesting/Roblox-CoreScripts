local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Text = require(Foundation.Components.Text)

local React = require(parent.React)
local Translator = require(Foundation.Utility.Localization.Translator)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Types = require(Foundation.Components.Types)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ControlState = require(Foundation.Enums.ControlState)

local InputLabelSize = require(Foundation.Enums.InputLabelSize)

local function labelText(inputLabel: string, isRequired: boolean?) -- 1 equivalent call inferred from this helper
	if isRequired == nil or isRequired == React.None then
		return inputLabel
	end

	if isRequired then
		return inputLabel .. " *"
	end
	return (Translator:FormatByKey("CommonUI.Controls.Input.Optional", { inputLabel = inputLabel }))
end

local v = {
	size = InputLabelSize.Medium,
	testId = "--foundation-input-label",
}

local function InputLabel(input, ref)
	local result = withDefaults(input, v)
	local result2 = React.useMemo(function()
		if result.onHover ~= nil then
			return function(p)
				result.onHover(p == ControlState.Hover)
			end
		end
		return nil
	end, { result.onHover })

	return React.createElement(
		Text,
		withCommonProps(result, {
			Text = labelText(result.Text, result.isRequired), -- inferred equivalent call
			RichText = result.RichText,

			selection = { Selectable = false },
			onActivated = if not result.isDisabled then result.onActivated else nil,
			onStateChanged = if not result.isDisabled then result2 else nil,
			stateLayer = { affordance = StateLayerAffordance.None },
			textStyle = result.textStyle,
			tag = {
				["size-0 auto-xy text-wrap text-align-x-left text-align-y-top"] = true,
				["padding-top-xxsmall"] = result.size ~= InputLabelSize.XSmall,
				["content-muted"] = result.isDisabled,
				["content-emphasis"] = not result.isDisabled,
				["text-body-small"] = result.size == InputLabelSize.Small or result.size == InputLabelSize.XSmall,
				["text-body-medium"] = result.size == InputLabelSize.Medium,
				["text-body-large"] = result.size == InputLabelSize.Large,
			},
			ref = ref,
		})
	)
end

return React.memo(React.forwardRef(InputLabel))