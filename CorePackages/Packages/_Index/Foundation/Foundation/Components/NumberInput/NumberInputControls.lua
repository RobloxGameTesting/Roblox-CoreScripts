local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)
local ReactIs = require(parent.ReactIs)

local useTokens = require(Foundation.Providers.Style.useTokens)

local Components = Foundation.Components
local Constants = require(Foundation.Constants)
local Icon = require(Components.Icon)
local Types = require(Foundation.Components.Types)
local View = require(Components.View)
local blendTransparencies = require(Foundation.Utility.blendTransparencies)
local mapBindable = require(Foundation.Utility.mapBindable)

local useNumberInputVariants = require(Components.NumberInput.useNumberInputVariants)

local InputSize = require(Foundation.Enums.InputSize)

local IconSize = require(Foundation.Enums.IconSize)

local InputVariant = require(Foundation.Enums.InputVariant)

local NumberInputControlsVariant = require(Foundation.Enums.NumberInputControlsVariant)

local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)

local function IncrementButton(props)
	local tokens = useTokens()

	local cursor = React.useMemo(function()
		return {
			radius = UDim.new(0, props.radius),
			offset = tokens.Size.Size_150,
			borderWidth = tokens.Stroke.Thicker,
		}
	end, { props.radius, tokens.Size.Size_150, tokens.Stroke.Thicker })

	return React.createElement(View, {
		onActivated = props.onActivated,
		isDisabled = not ReactIs.isBinding(props.isDisabled) and props.isDisabled,
		selection = {
			Selectable = mapBindable(props.isDisabled, function(flag)
				return not flag
			end),
		},
		stateLayer = {
			affordance = mapBindable(props.isDisabled, function(flag)
				return if flag then StateLayerAffordance.None else StateLayerAffordance.Background
			end),
		},
		cursor = cursor,
		cornerRadius = UDim.new(0, props.radius),
		Size = UDim2.fromOffset(props.size, props.size),
		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Divider = if props.hasDivider
			then React.createElement(View, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = UDim2.new(0, tokens.Stroke.Standard, 1, 0),
				backgroundStyle = tokens.Color.Stroke.Default,
				testId = `{props.testId}--divider`,
			})
			else nil,

		Icon = React.createElement(Icon, {
			name = props.icon,
			size = props.iconSize,
			style = mapBindable(props.isDisabled, function(flag)
				return {
					Color3 = tokens.Color.ActionUtility.Foreground.Color3,
					Transparency = if flag
						then blendTransparencies(
							tokens.Color.ActionUtility.Foreground.Transparency,
							Constants.DISABLED_TRANSPARENCY
						)
						else tokens.Color.ActionUtility.Foreground.Transparency,
				}
			end),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			testId = `{props.testId}--icon`,
		}),
	})
end

local function IncrementControls(props)
	local tokens = useTokens()
	local numberInputVariants = useNumberInputVariants(tokens, props.size)
	local controls = numberInputVariants.controls

	return React.createElement(View, {
		tag = controls.tag,
		Size = UDim2.fromOffset(controls.width, controls.buttonSize),
		LayoutOrder = 1,
		testId = `{props.testId}--increment-buttons`,
	}, {
		ControlDecrement = React.createElement(IncrementButton, {
			icon = BuilderIcons.Icon.MinusSmall,
			iconSize = controls.iconSize,
			isDisabled = props.decrement.isDisabled,
			onActivated = props.decrement.onClick,
			radius = controls.radius,
			size = controls.buttonSize,
			LayoutOrder = 1,
			testId = `{props.testId}--decrement`,
		}),
		ControlIncrement = React.createElement(IncrementButton, {
			icon = BuilderIcons.Icon.PlusSmall,
			iconSize = controls.iconSize,
			hasDivider = props.hasDivider,
			isDisabled = props.increment.isDisabled,
			onActivated = props.increment.onClick,
			radius = controls.radius,
			size = controls.buttonSize,
			LayoutOrder = 2,
			testId = `{props.testId}--increment`,
		}),
	})
end

local function NumberInputControls(props)
	return React.createElement(IncrementControls, props)
end

return NumberInputControls