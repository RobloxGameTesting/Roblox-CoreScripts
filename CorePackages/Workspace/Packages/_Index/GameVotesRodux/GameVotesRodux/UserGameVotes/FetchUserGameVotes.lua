local GameVotesRodux = script:FindFirstAncestor("GameVotesRodux")
local parent = GameVotesRodux.Parent
local Promise = require(parent.Promise)
local PerformFetch = require(parent.Http).PerformFetch
local Logging = require(parent.AppCommonLib).Logging
local setNetworkingErrorToast = require(parent.RobloxAppToastsRodux).Thunks.SetNetworkingErrorToast
local GetUserGameVotes = require(GameVotesRodux.UserGameVotes.GetUserGameVotes)
local SetUserGameVotes = require(GameVotesRodux.UserGameVotes.SetUserGameVotes)
local VoteStatus = require(GameVotesRodux.Enums.VoteStatus)

local function getUserVoteStatus(userVote) -- 1 equivalent call inferred from this helper
	if userVote == true then
		return VoteStatus.VotedUp
	elseif userVote == false then
		return VoteStatus.VotedDown
	elseif userVote == nil then
		return VoteStatus.NotVoted
	end
	return nil
end

local FetchUserGameVotes = {}

local function fetchKeymapper(p) -- 2 equivalent calls inferred from this helper
	return "luaapp.gamesapi.user-game-votes" .. p
end

function FetchUserGameVotes.Fetch(p, value)
	assert(
		type(value) == "string",
		string.format("FetchUserGameVotes thunk expects universeId to be a string, was %s", type(value))
	)

	return PerformFetch.Single(fetchKeymapper(value), function(object) -- inferred equivalent call
		return GetUserGameVotes(p, value):andThen(function(p)
			local responseBody = p.responseBody

			if responseBody ~= nil and responseBody.canVote ~= nil and responseBody.reasonForNotVoteable ~= nil then
				local userVoteStatus = getUserVoteStatus(responseBody.userVote) -- inferred equivalent call
				if userVoteStatus then
					object:dispatch(
						SetUserGameVotes(value, responseBody.canVote, userVoteStatus, responseBody.reasonForNotVoteable)
					)
				else
					Logging.warn("Response from GetUserGameVotes is malformed!")
					return Promise.reject({ HttpError = Enum.HttpError.OK })
				end
				return Promise.resolve(p)
			end
			Logging.warn("Response from GetUserGameVotes is malformed!")
			return Promise.reject({ HttpError = Enum.HttpError.OK })
		end, function(networkingErrorToast)
			object:dispatch(setNetworkingErrorToast(networkingErrorToast))
			return Promise.reject(networkingErrorToast)
		end)
	end)
end

function FetchUserGameVotes.GetFetchingStatus(p, p2)
	return PerformFetch.GetStatus(p, fetchKeymapper(p2)) -- inferred equivalent call
end

return FetchUserGameVotes