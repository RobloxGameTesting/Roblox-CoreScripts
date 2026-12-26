local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local StatusIndicator = require(Foundation.Components.StatusIndicator)
local StatusIndicatorSize = require(Foundation.Enums.StatusIndicatorSize)
local StatusIndicatorVariant = require(Foundation.Enums.StatusIndicatorVariant)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function MorphingRowIndicator(props)
	local tokens = useTokens()
	local value = props.indicator and props.indicator.value

	local badge
	if value ~= nil then
		badge = React.createElement(StatusIndicator, {
			value = value,
			max = 99,
			variant = StatusIndicatorVariant.Emphasis,
			size = props.size,
			mask = props.mask,
			testId = props.testId,
		})
	elseif props.indicator ~= nil then
		badge = React.createElement(StatusIndicator, {
			variant = StatusIndicatorVariant.Emphasis,
			mask = props.mask,
			testId = props.testId,
		})
	end

	if badge ~= nil then
		return (React.createElement(View, {
			GroupTransparency = props.transparency,
			padding = if props.mask ~= nil then tokens.Stroke.Thicker else nil,
			tag = "auto-xy",
		}, { Badge = badge }))
	end
	return nil
end

return MorphingRowIndicator