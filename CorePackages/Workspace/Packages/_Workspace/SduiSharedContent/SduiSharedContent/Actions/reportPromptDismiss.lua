local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")

local HttpService = game:GetService("HttpService")

local parent = SduiSharedContent.Parent
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

return function(callback, promptType: string, promptId: string?)
	local urlBuilder = UrlBuilder.fromString("apis:modals-api/v1/prompts/dismiss")

	return callback(urlBuilder(), "POST", {
		postBody = HttpService:JSONEncode({ promptType = promptType, promptId = promptId }),
	})
end