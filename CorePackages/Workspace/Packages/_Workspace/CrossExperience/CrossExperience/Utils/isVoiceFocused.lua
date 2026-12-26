local CrossExperience = script:FindFirstAncestor("CrossExperience")

local Constants = require(CrossExperience.Constants)

local v
local flag = false
local function fn() -- 1 equivalent call inferred from this helper
	if not flag then
		local success, result = pcall(function()
			return game:GetService("AudioFocusService")
		end)
		if success and result then
			v = result
		end
		flag = true
	end
	return v
end

return function(): boolean
	local result = fn() -- inferred equivalent call
	if not result then
		return false
	end
	return result:GetFocusedContextId() == Constants.AUDIO_FOCUS_MANAGEMENT.CEV.CONTEXT_ID
end