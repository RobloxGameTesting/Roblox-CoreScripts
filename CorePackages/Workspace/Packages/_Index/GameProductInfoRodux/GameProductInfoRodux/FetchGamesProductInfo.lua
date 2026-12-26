local GameProductInfoRodux = script:FindFirstAncestor("GameProductInfoRodux")
local parent = GameProductInfoRodux.Parent
local Promise = require(parent.Promise)
local Result = require(parent.Result)
local PerformFetch = require(parent.Http).PerformFetch
local Logging = require(parent.AppCommonLib).Logging
local SetGamesProductInfo = require(GameProductInfoRodux.SetGamesProductInfo)
local GamesGetProductInfo = require(GameProductInfoRodux.GamesGetProductInfo)
local GameProductInfo = require(GameProductInfoRodux.GameProductInfo)

local FetchGamesProductInfo = {}

local function keyMapper(p) -- 4 equivalent calls inferred from this helper
	return "luaapp.gamesapi.games-product-info." .. p
end

FetchGamesProductInfo.KeyMapper = keyMapper

function FetchGamesProductInfo.Fetch(p, list)
	assert(type(list) == "table", "FetchGamesProductInfo thunk expects universeIds to be a table")
	assert(#list > 0, "FetchGamesProductInfo thunk expects universeIds count to be greater than 0")
	assert(
		#list <= 100,
		"FetchGamesProductInfo thunk expects universeIds count to not exceed " .. 100
	)

	return PerformFetch.Batch(list, keyMapper, function(object, list)
		return GamesGetProductInfo(p, list):andThen(function(p)
			local dict = {}
			for _, item in ipairs(list) do
				dict[keyMapper(item)] = Result.new(false, nil) -- inferred equivalent call
			end

			local data = p and p.responseBody and p.responseBody.data
			if data ~= nil then
				local byUniverseId = {}
				for _, v in ipairs(data) do
					GameProductInfo.fromJsonData(v)
						:match(function(p)
							byUniverseId[p.universeId] = p
							dict[keyMapper(p.universeId)] = Result.new(true, nil) -- inferred equivalent call
						end)
						:matchError(function(message)
							Logging.warn(message)
						end)
				end

				if next(byUniverseId) then
					object:dispatch(SetGamesProductInfo(byUniverseId))
				end
			else
				Logging.warn("Response from GamesGetProductInfo is malformed!")
			end

			return Promise.resolve(dict)
		end, function(_)
			local dict = {}
			for _, item in ipairs(list) do
				dict[keyMapper(item)] = Result.new(false, nil) -- inferred equivalent call
			end
			return Promise.resolve(dict)
		end)
	end)
end

function FetchGamesProductInfo.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, keyMapper(p2)) -- inferred equivalent call
end

return FetchGamesProductInfo