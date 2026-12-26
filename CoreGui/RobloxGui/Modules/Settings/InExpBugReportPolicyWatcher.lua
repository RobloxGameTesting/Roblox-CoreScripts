local CorePackages = game:GetService("CorePackages")

local Signals = require(CorePackages.Packages.Signals)
local GetAppPolicyStore = require(CorePackages.Workspace.Packages.UniversalAppPolicy).GetAppPolicyStore

return {
	disposer = Signals.createEffect(function(p)
		if GetAppPolicyStore(false).getAppPolicy(p).getEnableInAppFeedbackAbuseReport() then
			local success, InExpBugReport = pcall(require, script.Parent.InExpBugReport)
			if not success then
				warn("Failure to Start CoreScript module InExpBugReport.\n" .. InExpBugReport)
			end
		end
	end),
}