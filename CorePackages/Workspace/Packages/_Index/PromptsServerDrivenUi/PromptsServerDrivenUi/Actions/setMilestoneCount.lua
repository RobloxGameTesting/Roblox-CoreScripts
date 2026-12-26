local PromptsServerDrivenUi = script:FindFirstAncestor("PromptsServerDrivenUi")
local parent = PromptsServerDrivenUi.Parent

local HttpService = game:GetService("HttpService")
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, milestoneId: string, count: number)
	local urlBuilder = UrlBuilder.fromString("apis:modals-api/v1/prompts/milestones/set")

	return callback(urlBuilder(), "POST", {
		postBody = HttpService:JSONEncode({ milestoneId = milestoneId, count = count }),
	})
end