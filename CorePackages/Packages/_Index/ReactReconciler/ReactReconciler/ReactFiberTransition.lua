local parent = script.Parent.Parent

local ReactSharedInternals = require(parent.Shared).ReactSharedInternals

local ReactCurrentBatchConfig = ReactSharedInternals.ReactCurrentBatchConfig

return {
	NoTransition = 0,
	requestCurrentTransition = function()
		return ReactCurrentBatchConfig.transition
	end,
}