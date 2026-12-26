local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local Constants = require(AbuseReportMenu.Components.Constants)
local Types = require(AbuseReportMenu.Components.Types)
local PlayerMenuActions = Constants.PlayerMenuActions

local function reportExperienceUIStateReducer(p, p2)
	local clone = table.clone(p)
	local kind = p2.type
	if kind == PlayerMenuActions.UpdateComment then
		clone.comment = p2.comment
	end
	return clone
end

return reportExperienceUIStateReducer