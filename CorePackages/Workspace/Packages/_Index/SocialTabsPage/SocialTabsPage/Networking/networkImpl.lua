local SocialTabsPage = script:FindFirstAncestor("SocialTabsPage")
local parent = SocialTabsPage.Parent

local HttpRequest = require(parent.HttpRequest)

local maxRetryCount = game:DefineFastInt("SocialTabsPageHttpRetryCount", 3)

return HttpRequest.config({
	requestFunction = HttpRequest.requestFunctions.RequestInternal,
	maxRetryCount = maxRetryCount,
})