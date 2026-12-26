local BugReporting = script:FindFirstAncestor("BugReporting")
local parent = BugReporting.Parent

local getAppFeaturePolicies = require(parent.UniversalAppPolicy).getAppFeaturePolicies

local function isInAppFeedbackAbuseReportEnabled()
	return getAppFeaturePolicies().getEnableInAppFeedbackAbuseReport()
end

return isInAppFeedbackAbuseReportEnabled