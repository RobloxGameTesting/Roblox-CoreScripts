local InterventionShared = script:FindFirstAncestor("InterventionShared")
local InterventionAnalytics = require(InterventionShared.InterventionAnalytics)

local InterventionTypes = InterventionAnalytics.Constants.InterventionTypes

local function determineUFRInterventionType(text: string?)
	local text2 = if text then text:lower() else ""

	if string.find(text2, "nudge") then
		return InterventionTypes.UFRNudge
	end

	if string.find(text2, "timeout") then
		return InterventionTypes.UFRTimeout
	end

	return InterventionTypes.UFRTimeout
end

return determineUFRInterventionType