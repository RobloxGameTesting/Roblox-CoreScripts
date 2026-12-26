local GameVotesRodux = script:FindFirstAncestor("GameVotesRodux")
local parent = GameVotesRodux.Parent
local Promise = require(parent.Promise)
local PerformFetch = require(parent.Http).PerformFetch
local Logging = require(parent.AppCommonLib).Logging
local setNetworkingErrorToast = require(parent.RobloxAppToastsRodux).Thunks.SetNetworkingErrorToast
local SetGameVotes = require(GameVotesRodux.GameVotes.SetGameVotes)
local GetGameVotes = require(GameVotesRodux.GameVotes.GetGameVotes)

local FetchGameVotes = {}

local function fetchKeymapper(p) -- 2 equivalent calls inferred from this helper
	return "luaapp.gamesapi.game-votes" .. p
end

function FetchGameVotes.Fetch(p, value)
	assert(
		type(value) == "string",
		string.format("FetchGameVotes thunk expects universeId to be a string, was %s", type(value))
	)

	return PerformFetch.Single(fetchKeymapper(value), function(object) -- inferred equivalent call
		return GetGameVotes(p, value):andThen(function(p)
			local responseBody = p.responseBody

			if responseBody ~= nil and responseBody.upVotes ~= nil and responseBody.downVotes ~= nil then
				object:dispatch(
					SetGameVotes(
						value,
						if responseBody.upVotes < 0 then 0 else responseBody.upVotes,
						if responseBody.downVotes < 0 then 0 else responseBody.downVotes
					)
				)
				return Promise.resolve(p)
			end
			Logging.warn("Response from GetGameVotes is malformed!")
			return Promise.reject({ HttpError = Enum.HttpError.OK })
		end, function(networkingErrorToast)
			object:dispatch(setNetworkingErrorToast(networkingErrorToast))
			return Promise.reject(networkingErrorToast)
		end)
	end)
end

function FetchGameVotes.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, fetchKeymapper(p2)) -- inferred equivalent call
end

return FetchGameVotes