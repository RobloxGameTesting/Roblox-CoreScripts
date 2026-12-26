local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)

local Constants = require(Foundation.Constants)

local Components = Foundation.Components
local InternalInput = require(Components.InternalInput)
local Knob = require(Components.Knob)
local PresentationContext = require(Foundation.Providers.Style.PresentationContext)
local Types = require(Components.Types)
local useUncontrolledState = require(Components.InternalInput.useUncontrolledState)

local BuilderIcons = require(parent.BuilderIcons)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)

local ColorNamespace = require(Foundation.Enums.ColorNamespace)
local ControlState = require(Foundation.Enums.ControlState)

local useToggleVariants = require(script.Parent.useToggleVariants)

local InputSize = require(Foundation.Enums.InputSize)

local InputLabelSize = require(Foundation.Enums.InputLabelSize)

local InputPlacement = require(Foundation.Enums.InputPlacement)

local useInputGroupDefaults = require(Components.InternalInputGroup.useInputGroupDefaults)

local v = { frequency = 4 }

local v2 = {
	size = InputSize.Medium,
	placement = InputPlacement.Start,
	Selectable = true,
	testId = "--foundation-toggle",
}

local value = { colorNamespace = ColorNamespace.Color }

local function Toggle(p, ref)
	local inputGroupDefaults = useInputGroupDefaults(p, v2)
	local tokens = useTokens()
	local toggleVariants = useToggleVariants(tokens, inputGroupDefaults.size)
	local isChecked, onActivated = useUncontrolledState(inputGroupDefaults.isChecked, inputGroupDefaults.onActivated)

	local size = if inputGroupDefaults.size == InputSize.Large then InputSize.Medium else inputGroupDefaults.size
	local v3 = if isChecked then 1 else 0
	local state, setState = React.useBinding(v3)
	local ref2 = React.useRef(nil)

	local position = state:map(function(alpha)
		return toggleVariants.knob.offPosition:Lerp(toggleVariants.knob.onPosition, alpha)
	end)

	React.useEffect(function()
		local singleMotor = Otter.createSingleMotor(v3)
		ref2.current = singleMotor
		singleMotor:start()

		singleMotor:onStep(function(p)
			setState(p)
		end)

		return function()
			singleMotor:destroy()
		end
	end, {})

	React.useEffect(function()
		local v4 = if isChecked then 1 else 0

		if ref2.current then
			ref2.current:setGoal(Otter.spring(v4, v))
		end
	end, { isChecked })

	return React.createElement(
		InternalInput,
		withCommonProps(inputGroupDefaults, {
			isChecked = isChecked,
			isDisabled = inputGroupDefaults.isDisabled,
			onActivated = onActivated,
			label = {
				text = inputGroupDefaults.label,
				position = Constants.INPUT_PLACEMENT_TO_LABEL_ALIGNMENT[inputGroupDefaults.placement],
				hint = inputGroupDefaults.hint,
			},
			customVariantProps = toggleVariants.input,
			size = inputGroupDefaults.size,
			Selectable = inputGroupDefaults.Selectable,
			NextSelectionUp = inputGroupDefaults.NextSelectionUp,
			NextSelectionDown = inputGroupDefaults.NextSelectionDown,
			NextSelectionLeft = inputGroupDefaults.NextSelectionLeft,
			NextSelectionRight = inputGroupDefaults.NextSelectionRight,
			ref = ref,
		}),
		React.createElement(PresentationContext.Provider, { value = value }, {
			Knob = React.createElement(Knob, {
				size = size,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = position,
				hasShadow = false,
				icon = if isChecked
					then {
						name = BuilderIcons.Icon.Check,
						variant = BuilderIcons.IconVariant.Regular,
					}
					else nil,

				testId = `{inputGroupDefaults.testId}--knob`,
			}),
		})
	)
end

return React.memo(React.forwardRef(Toggle))