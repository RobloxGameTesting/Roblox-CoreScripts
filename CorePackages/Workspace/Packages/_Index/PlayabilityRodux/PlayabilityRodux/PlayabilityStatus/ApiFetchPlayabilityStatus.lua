local PlayabilityRodux = script:FindFirstAncestor("PlayabilityRodux")
local parent = PlayabilityRodux.Parent

local Promise = require(parent.Promise)
local Result = require(parent.Result)
local PerformFetch = require(parent.Http).PerformFetch
local GamesMultigetPlayabilityStatus = require(PlayabilityRodux.PlayabilityStatus.GamesMultigetPlayabilityStatus)
local SetPlayabilityStatus = require(PlayabilityRodux.PlayabilityStatus.SetPlayabilityStatus)
local PlayabilityStatusModel = require(PlayabilityRodux.PlayabilityStatus.PlayabilityStatusModel)

local Logger = require(PlayabilityRodux.Logger)

local function keyMapper(p) -- 4 equivalent calls inferred from this helper
	return "luaapp.gamesapi.playabilitystatus." .. p
end

local ApiFetchPlayabilityStatus = {}

ApiFetchPlayabilityStatus.KeyMapper = keyMapper

function ApiFetchPlayabilityStatus.Fetch(p, list)
	assert(type(list) == "table", "ApiFetchPlayabilityStatus thunk expects universeIds to be a table")
	assert(#list > 0, "ApiFetchPlayabilityStatus thunk expects universeIds count to be greater than 0")
	assert(
		#list <= 100,
		"ApiFetchPlayabilityStatus thunk expects universeIds count to not exceed " .. 100
	)

	return PerformFetch.Batch(list, keyMapper, function(object, list)
		return GamesMultigetPlayabilityStatus(p, list):andThen(function(p)
			local dict = {}
			for _, item in ipairs(list) do
				dict[keyMapper(item)] = Result.new(false, nil) -- inferred equivalent call
			end

			local responseBody = p and p.responseBody
			if responseBody ~= nil then
				local byUniverseId = {}
				for _, v in pairs(responseBody) do
					local playabilityStatusModel = PlayabilityStatusModel.fromJsonData(v)

					playabilityStatusModel:match(function(p)
						byUniverseId[p.universeId] = p
						dict[keyMapper(tostring(v.universeId))] = Result.new(true, nil) -- inferred equivalent call
					end)
						:matchError(function(message)
							warn(message)
						end)
				end

				if next(byUniverseId) then
					object:dispatch(SetPlayabilityStatus(byUniverseId))
				end
			else
				Logger:warning("Response from GameGetVotes is malformed!")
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

function ApiFetchPlayabilityStatus.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, keyMapper(p2)) -- inferred equivalent call
end

return ApiFetchPlayabilityStatus