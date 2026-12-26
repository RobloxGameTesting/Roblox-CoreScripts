local GameDetailRodux = script:FindFirstAncestor("GameDetailRodux")
local parent = GameDetailRodux.Parent

local Promise = require(parent.Promise)
local ArgCheck = require(parent.ArgCheck)
local Result = require(parent.Result)
local PerformFetch = require(parent.Http).PerformFetch

local GamesMultigetDetails = require(script.Parent.GamesMultigetDetails)
local AddGameDetails = require(GameDetailRodux.GameDetails.AddGameDetails)
local SetGameDetailError = require(GameDetailRodux.GameDetails.SetGameDetailError)
local GameDetailModel = require(GameDetailRodux.GameDetails.GameDetailModel)
local EnumGameDetailErrorTypes = require(parent.DiscoveryTypes).EnumGameDetailErrorTypes

local Logger = require(GameDetailRodux.Logger)

local ApiFetchGameDetails = {}

local function keyMapper(p) -- 2 equivalent calls inferred from this helper
	return "luaapp.gamesapi.games." .. p
end

ApiFetchGameDetails.KeyMapper = keyMapper

function ApiFetchGameDetails.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, keyMapper(p2)) -- inferred equivalent call
end

function ApiFetchGameDetails.Fetch(p, p2)
	ArgCheck.isType(p2, "table", "ApiFetchGameDetails: universeIds")

	return PerformFetch.Batch(p2, keyMapper, function(object, items)
		return GamesMultigetDetails(p, items):andThen(function(p)
			local dict = {}

			local data = p and p.responseBody and p.responseBody.data
			if data ~= nil then
				local gameDetailModelsById = {}

				for _, v in ipairs(data) do
					local gameDetailModel = GameDetailModel.fromJsonData(v)
					gameDetailModelsById[gameDetailModel.id] = gameDetailModel
					dict[keyMapper(gameDetailModel.id)] = Result.new(true, gameDetailModel) -- inferred equivalent call
				end

				for _, item in pairs(items) do
					if not gameDetailModelsById[item] then
						object:dispatch(SetGameDetailError(item, EnumGameDetailErrorTypes.ExperienceUnavailable))
					end
				end

				if next(gameDetailModelsById) then
					object:dispatch(AddGameDetails(gameDetailModelsById))
				end
			else
				Logger:warning("Response from GamesMultigetDetails is malformed!")
			end

			return Promise.resolve(dict)
		end, function(_)
			return Promise.resolve({})
		end)
	end)
end

return ApiFetchGameDetails