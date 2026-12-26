local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local parent5 = parent4.Parent

local React = require(parent5.React)
local LuauPolyfill = require(parent5.LuauPolyfill)

local Types = require(parent.Types)
local Constants = require(parent.Constants)
local TooltipController = require(parent.TooltipController)
local ControlState = require(parent4.Core.Control.Enum.ControlState)

local UIBloxConfig = require(parent4.UIBloxConfig)

local function HoverController(props)
	local active, setActive = React.useState(false)
	local ref = React.useRef(tick())

	React.useEffect(function()
		return function()
			ref.current = tick()
		end
	end, if UIBloxConfig.enableTooltipV2HoverControllerReRenderFix then {} else nil)

	local delayTime = props.delayTime or Constants.DEFAULT_DELAY_TIME

	local callback = React.useCallback(function(a, b)
		if props.disabled then
			setActive(false)
			return
		end
		if b == ControlState.Hover or b == ControlState.Selected then
			local current = ref.current
			delay(delayTime, function()
				if ref.current == current then
					setActive(true)
				end
			end)
		elseif a == ControlState.Hover or a == ControlState.Selected then
			ref.current = tick()
			setActive(false)
		end
	end, { delayTime })

	local props2 = LuauPolyfill.Object.assign({}, props, {
		delayTime = LuauPolyfill.Object.None,
		active = active,
		renderTriggerPoint = function(p)
			return props.renderTriggerPoint(p, callback)
		end,
	})

	return React.createElement(TooltipController, props2)
end

return HoverController