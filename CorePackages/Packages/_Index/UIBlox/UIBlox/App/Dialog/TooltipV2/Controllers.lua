local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local LuauPolyfill = require(parent5.LuauPolyfill)

local Types = require(parent.Types)
local TooltipController = require(parent.TooltipController)
local HoverController = require(parent.HoverController)

local function createControllerFunction(controller) -- 2 equivalent calls inferred from this helper
	return function(tooltipProps, p, renderTriggerPoint)
		local props = LuauPolyfill.Object.assign({}, p, {
			tooltipProps = tooltipProps,
			renderTriggerPoint = renderTriggerPoint,
		})

		return React.createElement(controller, props)
	end
end

return {
	withTooltip = createControllerFunction(TooltipController), -- inferred equivalent call

	withHoverTooltip = createControllerFunction(HoverController), -- inferred equivalent call
}