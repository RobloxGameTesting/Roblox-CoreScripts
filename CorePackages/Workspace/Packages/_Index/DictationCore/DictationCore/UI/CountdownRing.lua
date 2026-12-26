local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local function toPercent(value: number): number
	return math.clamp(value, 0, 1) * 100
end

local function CountdownRing(props)
	local value = React.useMemo(function()
		return props.countdownProgress:map(toPercent)
	end, { props.countdownProgress })

	return React.createElement(Foundation.Progress, {
		tag = "position-center-center anchor-center-center",
		shape = Foundation.Enums.ProgressShape.Circle,
		size = Foundation.Enums.ProgressSize.Medium,
		value = value,
		ZIndex = 2,
	})
end

return React.memo(CountdownRing)