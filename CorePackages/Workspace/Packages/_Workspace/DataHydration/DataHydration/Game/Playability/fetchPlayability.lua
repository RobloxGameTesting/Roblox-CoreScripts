local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpRequest = require(parent.HttpRequest)

local Url = Http.Url

local function requestPlayability(list)
	local text = table.concat(list, ",")

	local text2 = string.format("%sv1/games/multiget-playability-status?universeIds=%s", Url.GAME_URL, text)
	local config = HttpRequest.config({
		requestFunction = function(p: string, p2: string, p3)
			return HttpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
		end,
	})

	return config(text2, "GET")
end

return requestPlayability