local CorePackages = game:GetService("CorePackages")

local UniversalAppPolicy = require(CorePackages.Workspace.Packages.UniversalAppPolicy)

return function()
	local canSeeChatTab = UniversalAppPolicy.getAppFeaturePolicies().getCanSeeChatTab()

	return canSeeChatTab
end