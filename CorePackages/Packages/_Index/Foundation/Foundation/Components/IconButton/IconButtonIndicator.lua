local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local StatusIndicator = require(Foundation.Components.StatusIndicator)
local Types = require(Foundation.Components.Types)
local blendColors = require(Foundation.Utility.blendColors)
local getStateLayerStyle = require(Foundation.Components.Interactable.getStateLayerStyle)
local getStatusIndicatorMaskWidth = require(Foundation.Components.StatusIndicator.getStatusIndicatorMaskWidth)
local getStatusIndicatorSize = require(Foundation.Components.StatusIndicator.getStatusIndicatorSize)
local joinBindables = require(Foundation.Utility.joinBindables)
local useIconButtonIndicatorVariants = require(script.Parent.useIconButtonIndicatorVariants)
local useTokens = require(Foundation.Providers.Style.useTokens)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local ControlState = require(Foundation.Enums.ControlState)
local IconButtonIndicatorType = require(Foundation.Enums.IconButtonIndicatorType)
local InputSize = require(Foundation.Enums.InputSize)
local StateLayerMode = require(Foundation.Enums.StateLayerMode)
local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)

local function IconButtonIndicator(props)
	local tokens = useTokens()
	local indicator = props.indicator

	local flag = props.buttonVariant ~= ButtonVariant.Utility
	local isOverMedia
	if indicator.isOverMedia ~= nil then
		isOverMedia = indicator.isOverMedia
	else
		isOverMedia = props.buttonVariant == ButtonVariant.OverMedia
	end
	local kind = indicator.type or IconButtonIndicatorType.Activity

	local value
	if
		kind == IconButtonIndicatorType.Activity
		and (props.buttonSize == InputSize.Medium or props.buttonSize == InputSize.Large)
	then
		value = indicator.value
	end

	local iconButtonIndicatorVariants = useIconButtonIndicatorVariants(
		tokens,
		props.buttonSize,
		flag,
		props.isCircular,
		kind,
		value ~= nil,
		isOverMedia
	)

	local offset = math.round(iconButtonIndicatorVariants.offset)

	local sum = getStatusIndicatorSize(tokens, iconButtonIndicatorVariants.size, value ~= nil) / 2
		+ getStatusIndicatorMaskWidth(tokens)
	local min = math.min(props.buttonRadius, props.buttonHalfSize)
	local sum2 = (props.buttonHalfSize - min) * 1.4142135623730951 + min
	local flag2 = offset + sum <= props.buttonHalfSize and sum2 >= offset * 1.4142135623730951 + sum
	local controlState = if not flag and flag2 then props.controlState else nil

	local mask = if isOverMedia then nil else indicator.mask or tokens.Color.Surface.Surface_0
	local mask2 = React.useMemo(function()
		if mask == nil or controlState == nil then
			return mask
		end
		return joinBindables(
			{ mask = mask, state = controlState, mode = props.stateLayerMode },
			function(data)
				return blendColors(data.mask, getStateLayerStyle(tokens, data.mode, data.state))
			end
		)
	end, { tokens, mask, controlState, props.stateLayerMode })

	local vector2 = Vector2.new(0.5, 0.5)
	local udim = UDim2.new(0.5, offset, 0.5, offset * iconButtonIndicatorVariants.verticalDirection)
	local testId = `{props.testId}--indicator`

	if value ~= nil then
		return (React.createElement(StatusIndicator, {
			value = value,
			max = indicator.max,
			variant = StatusIndicatorVariant.Emphasis,
			size = iconButtonIndicatorVariants.size,
			mask = mask2,
			AnchorPoint = vector2,
			Position = udim,
			ZIndex = 2,
			testId = testId,
		}))
	end
	return (React.createElement(StatusIndicator, {
		variant = StatusIndicatorVariant.Emphasis,
		size = iconButtonIndicatorVariants.size,
		mask = mask2,
		AnchorPoint = vector2,
		Position = udim,
		ZIndex = 2,
		testId = testId,
	}))
end

return React.memo(IconButtonIndicator)