local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder

local Url = Http.Url

local function requestUserVote(universeId: string)
	local result = UrlBuilder.new({
		base = Url.GAME_URL,
		path = "v1/games/{universeId}/votes/user",
	})({ universeId = universeId })

	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	return config(result, "GET")
end

return requestUserVote