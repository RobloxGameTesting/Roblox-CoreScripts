local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)
local Http = require(parent.Http)

local UserVoteFeedbackMetdataUrlBuilder = require(script.Parent.UserVoteFeedbackMetdataUrlBuilder)

local function fetchUserVoteFeedbackMetadata(path: string)
	local userVoteFeedbackMetadataUrl = UserVoteFeedbackMetdataUrlBuilder.buildUserVoteFeedbackMetadataUrl(path)

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	return config(userVoteFeedbackMetadataUrl, "GET")
end

return fetchUserVoteFeedbackMetadata