local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)

local GameDeveloperProductUrlBuilder = require(script.Parent.GameDeveloperProductUrlBuilder)

local config = HttpRequest.config({
	requestFunction = function(p: string, p2: string, p3)
		return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
})

local function parseStatusCounts(responseBody)
	local counts = {}
	if typeof(responseBody) ~= "table" then
		return counts
	end
	for _, item in ipairs(responseBody) do
		if typeof(item) == "table" and item.actionArgs and item.receipt then
			for _, actionArg in ipairs(item.actionArgs) do
				if actionArg.Key == "productId" and actionArg.Value then
					counts[tostring(actionArg.Value)] = (counts[tostring(actionArg.Value)] or 0) + 1
				end
			end
		end
	end
	return counts
end

local function fetchGameDeveloperProductStatuses(playerId: string, placeId: string)
	local statusesUrl = GameDeveloperProductUrlBuilder.buildStatusesUrl({ playerId = playerId, placeId = placeId })
	return config(statusesUrl, "GET"):andThen(function(p)
		return {
			playerId = playerId,
			placeId = placeId,
			counts = parseStatusCounts(p and p.responseBody),
		}
	end)
end

return {
	fetch = fetchGameDeveloperProductStatuses,
	_parseStatusCounts = parseStatusCounts,
}