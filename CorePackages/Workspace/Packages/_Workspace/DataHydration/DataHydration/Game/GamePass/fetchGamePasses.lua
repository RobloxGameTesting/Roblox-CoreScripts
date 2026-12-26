local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local HttpRequest = require(parent.HttpRequest)

local GamePassStoreTypes = require(script.Parent.GamePassStoreTypes)
local GamePassUrlBuilder = require(script.Parent.GamePassUrlBuilder)

local config = HttpRequest.config({
	requestFunction = function(p: string, p2: string, p3)
		return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
})

local function fetchGamePasses(universeId: string)
	local gamePassesUrl = GamePassUrlBuilder.buildGamePassesUrl({ universeId = universeId })
	return config(gamePassesUrl, "GET"):andThen(function(p)
		local gamePasses = p.responseBody and p.responseBody.gamePasses or {}
		return { universeId = universeId, gamePasses = gamePasses }
	end)
end

return fetchGamePasses