local CrossExperience = script:FindFirstAncestor("CrossExperience")

local Constants = require(CrossExperience.Constants)
local observeCurrentContextId = require(CrossExperience.Utils.observeCurrentContextId)

return function(callback)
	local lastValue
	observeCurrentContextId(function(p)
		local flag = p == Constants.AUDIO_FOCUS_MANAGEMENT.CEV.CONTEXT_ID
		if flag ~= lastValue then
			lastValue = flag
			callback(lastValue)
		end
	end)
end