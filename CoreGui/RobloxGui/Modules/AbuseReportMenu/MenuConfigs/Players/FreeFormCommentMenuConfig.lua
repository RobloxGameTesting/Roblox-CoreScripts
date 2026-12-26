local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")
local Types = require(AbuseReportMenu.Components.Types)
local Constants = require(AbuseReportMenu.Components.Constants)

return {
	componentType = "freeComments",
	getIsVisible = function(_): boolean
		return true
	end,
	onUpdate = function(comment: string, _, callback, p)
		p.analyticsDispatch({
			type = Constants.AnalyticsActions.SetCommentAdded,
			commentAdded = #comment > 0,
		})
		callback({ type = Constants.PlayerMenuActions.UpdateComment, comment = comment })
	end,
	componentName = "FreeComments",
}