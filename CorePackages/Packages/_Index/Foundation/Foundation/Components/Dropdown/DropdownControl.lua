local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Components = Foundation.Components
local BaseMenu = require(Components.BaseMenu)
local View = require(Components.View)

local Constants = require(Foundation.Constants)
local Icon = require(Components.Icon)
local InputField = require(Components.InputField)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local Text = require(Components.Text)
local Types = require(Foundation.Components.Types)

local blendTransparencies = require(Foundation.Utility.blendTransparencies)
local getInputTextSize = require(Foundation.Utility.getInputTextSize)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local useDropdownVariants = require(script.Parent.useDropdownVariants)

local ControlState = require(Foundation.Enums.ControlState)

local CursorType = require(Foundation.Enums.CursorType)

local InputSize = require(Foundation.Enums.InputSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local BuilderIcons = require(parent.BuilderIcons)
local ChevronLargeUp = BuilderIcons.Icon.ChevronLargeUp
local ChevronLargeDown = BuilderIcons.Icon.ChevronLargeDown

local v = {
	variant = InputVariant.Standard,
	isMenuOpen = false,
	placeholder = "",
	Selectable = true,
}

local function DropdownControl(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()
	local state, onStateChanged = React.useState(ControlState.Initialize)
	local flag = result.item == nil
	local dropdownVariants = useDropdownVariants(
		tokens,
		result.size,
		result.variant,
		state,
		flag,
		result.hasError or false,
		result.isMenuOpen,
		state == ControlState.Hover
	)

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, tokens.Radius.Small),
			offset = tokens.Size.Size_200,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { tokens })

	return React.createElement(
		InputField,
		withCommonProps(result, {
			size = getInputTextSize(result.size),
			hasError = result.hasError,
			isDisabled = result.isDisabled,
			label = result.label,
			hint = result.hint,
			ref = ref,
			width = result.width,

			input = function(_)
				local createElement = React.createElement

				local isDisabled = result.isDisabled
				local onActivated = result.onActivated
				local selection = {
					Selectable = not result.isDisabled and result.Selectable,
					NextSelectionUp = result.NextSelectionUp,
					NextSelectionDown = result.NextSelectionDown,
					NextSelectionLeft = result.NextSelectionLeft,
					NextSelectionRight = result.NextSelectionRight,
				}

				local stateLayer = { affordance = StateLayerAffordance.None }
				local backgroundStyle

				if dropdownVariants.container.bgStyle then
					backgroundStyle = {
						Color3 = dropdownVariants.container.bgStyle.Color3,
						Transparency = if result.isDisabled
							then blendTransparencies(
								dropdownVariants.container.bgStyle.Transparency,
								Constants.DISABLED_TRANSPARENCY
							)
							else dropdownVariants.container.bgStyle.Transparency,
					}
				else
					backgroundStyle = nil
				end

				local stroke

				if dropdownVariants.container.strokeStyle then
					stroke = {
						Color = dropdownVariants.container.strokeStyle.Color3,
						Transparency = if result.isDisabled
							then blendTransparencies(
								dropdownVariants.container.strokeStyle.Transparency,
								Constants.DISABLED_TRANSPARENCY
							)
							else dropdownVariants.container.strokeStyle.Transparency,
						Thickness = dropdownVariants.container.strokeThickness,
						BorderStrokePosition = Enum.BorderStrokePosition.Inner,
					}
				else
					stroke = nil
				end

				local props = {
					onStateChanged = onStateChanged,
					isDisabled = isDisabled,
					onActivated = onActivated,
					selection = selection,
					cursor = cursor,
					stateLayer = stateLayer,
					backgroundStyle = backgroundStyle,
					stroke = stroke,
					tag = dropdownVariants.container.tag,
					ref = result.inputRef,
					testId = `{result.testId}--control`,
				}

				return createElement(View, props, {
					Text = React.createElement(Text, {
						LayoutOrder = 1,
						Text = if result.item then result.item.text else result.placeholder,
						tag = dropdownVariants.text.tag,
					}),
					Arrow = React.createElement(Icon, {
						LayoutOrder = 2,
						name = if result.isMenuOpen then ChevronLargeUp else ChevronLargeDown,
						size = dropdownVariants.arrow.size,
						style = if result.isDisabled then tokens.Color.Content.Muted else nil,
						tag = dropdownVariants.text.tag,
						testId = `{result.testId}--arrow`,
					}),
				})
			end,
		})
	)
end

return React.memo(React.forwardRef(DropdownControl))