local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local CorePackages = game:GetService("CorePackages")
local Constants = require(AbuseReportMenu.Components.Constants)
local Types = require(AbuseReportMenu.Components.Types)
local Cryo = require(CorePackages.Packages.Cryo)

return {
	componentType = "dropdown",
	getIsVisible = function(_): boolean
		return true
	end,
	getMenuItems = function(p)
		local abuseTypes
		if p.methodOfAbuse == "Voice Chat" then
			abuseTypes = Constants.PlayerVoiceAbuseTypes
		else
			abuseTypes = Constants.PlayerAbuseTypes
		end
		return Cryo.Dictionary.values(abuseTypes)
	end,
	onUpdateSelectedOption = function(p, _, callback, p2)
		p2.analyticsDispatch({ type = Constants.AnalyticsActions.IncrementReasonChanged })
		p2.analyticsDispatch({
			type = Constants.AnalyticsActions.SetReasonSelection,
			selection = p,
		})
		callback({ type = Constants.PlayerMenuActions.UpdateAbuseReason, abuseReason = p })
	end,
	fieldLabel = "ReasonForAbuse",
	componentName = "AbuseReason",
}