local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)

local StatusIndicator = require(Foundation.Components.StatusIndicator)
local StatusIndicatorSize = require(Foundation.Enums.StatusIndicatorSize)
local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local getStatusIndicatorSize = require(Foundation.Components.StatusIndicator.getStatusIndicatorSize)
local useTokens = require(Foundation.Providers.Style.useTokens)

local vector2 = if Flags.FoundationTileIconMatchHandoff
	then Vector2.new(43 / 48, 1 / 6)
	else Vector2.new(0.8885729807284855, 0.1853398044750813)

local function TileIconIndicator(props)
	local tokens = useTokens()
	local indicator = props.indicator
	local value = if props.isDotOnly then nil else indicator.value
	local flag = value ~= nil

	local size
	if not flag then
		size = StatusIndicatorSize.Small
	elseif props.isCompact then
		size = StatusIndicatorSize.Medium
	else
		size = StatusIndicatorSize.Large
	end

	local statusIndicatorSize = getStatusIndicatorSize(tokens, size, flag)
	local mask = indicator.mask or tokens.Color.Surface.Surface_0
	local testId = `{props.testId}--status-indicator`

	return React.createElement(View, {
		tag = "auto-x",
		Size = UDim2.fromOffset(0, statusIndicatorSize),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(vector2.X, statusIndicatorSize / 2, vector2.Y, 0),
		ZIndex = 3,
	}, {
		Indicator = if value ~= nil
			then React.createElement(StatusIndicator, {
				value = value,
				max = indicator.max,
				variant = indicator.variant or StatusIndicatorVariant.Emphasis,

				size = size,
				mask = mask,
				testId = testId,
			})
			else React.createElement(StatusIndicator, {
				variant = indicator.variant or StatusIndicatorVariant.Emphasis,
				size = size,
				mask = mask,
				testId = testId,
			}),
	})
end

return React.memo(TileIconIndicator)