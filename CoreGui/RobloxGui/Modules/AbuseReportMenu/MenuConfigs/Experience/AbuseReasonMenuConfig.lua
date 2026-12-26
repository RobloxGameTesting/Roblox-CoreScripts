local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)

return {
	componentType = "dropdown",
	getIsVisible = function(_): boolean
		return true
	end,
	getMenuItems = function(_)
		return {}
	end,
	onUpdateSelectedOption = function(_, _) end,
	readonlyValue = Constants.InappropriateContentAbuseReason,
	fieldLabel = "ReasonForAbuse",
	componentName = "AbuseReason",
}