local HttpService = game:GetService("HttpService")
local GameVotesRodux = script:FindFirstAncestor("GameVotesRodux")
local parent = GameVotesRodux.Parent
local Promise = require(parent.Promise)
local StatusCodes = require(parent.Http).StatusCodes
local ReasonForNotVoteable = require(GameVotesRodux.Enums.ReasonForNotVoteable)
local VoteStatus = require(GameVotesRodux.Enums.VoteStatus)
local SetUserGameVotes = require(GameVotesRodux.UserGameVotes.SetUserGameVotes)
local GamesPatchUserVotes = require(GameVotesRodux.UserGameVotes.GamesPatchUserVotes)
local toastType = require(parent.ToastRodux).Enums.ToastType
local setCurrentToastMessage = require(parent.ToastRodux).Actions.SetCurrentToastMessage
local SetGameVotes = require(GameVotesRodux.GameVotes.SetGameVotes)
local setNetworkingErrorToast = require(parent.RobloxAppToastsRodux).Thunks.SetNetworkingErrorToast
local PerformFetch = require(parent.Http).PerformFetch

local function getNewGameVotes(gameVote, value, value2)
	if value == value2 then
		return gameVote
	end

	local upVotes = gameVote and gameVote.upVotes
	local downVotes = gameVote and gameVote.downVotes
	if value2 == VoteStatus.VotedUp then
		upVotes += 1
		if value == VoteStatus.VotedDown then
			downVotes -= 1
		end
	elseif value2 == VoteStatus.VotedDown then
		downVotes += 1
		if value == VoteStatus.VotedUp then
			upVotes -= 1
		end
	elseif value2 == VoteStatus.NotVoted then
		if value == VoteStatus.VotedUp then
			upVotes -= 1
		elseif value == VoteStatus.VotedDown then
			downVotes -= 1
		end
	end

	return {
		upVotes = upVotes,
		downVotes = downVotes,
	}
end

local function isTooManyRequestsError(networkingErrorToast) -- 1 equivalent call inferred from this helper
	return networkingErrorToast
		and networkingErrorToast.HttpError == Enum.HttpError.OK
		and networkingErrorToast.StatusCode == StatusCodes.TOO_MANY_REQUESTS
end

local function isPlayGameError(networkingErrorToast): boolean
	if
		networkingErrorToast
		and networkingErrorToast.HttpError == Enum.HttpError.OK
		and networkingErrorToast.StatusCode == StatusCodes.FORBIDDEN
	then
		local success, result = pcall(function()
			return HttpService:JSONDecode(networkingErrorToast.Body)
		end)
		if success and result and result.errors then
			for _, err in ipairs(result.errors) do
				if err.code == 6 then
					return true
				end
			end
		end
	end
	return false
end

local function fetchKeymapper(p) -- 2 equivalent calls inferred from this helper
	return "luaapp.gamesapi.patch-user-votes" .. p
end

local PatchUserVotes = {}

PatchUserVotes.getNewGameVotes = getNewGameVotes

function PatchUserVotes.Patch(p, value, value2, value3)
	assert(
		type(value) == "string",
		string.format("PatchUserVotes thunk expects universeId to be a string, was %s", type(value))
	)

	assert(
		type(value2) == "string",
		string.format("PatchUserVotes thunk expects vote to be a string, was %s", type(value2))
	)

	assert(
		type(value3) == "string",
		string.format("PatchUserVotes thunk expects curVote to be a string, was %s", type(value3))
	)

	if value2 == value3 then
		return Promise.resolve()
	end

	return PerformFetch.Single(fetchKeymapper(value), function(object) -- inferred equivalent call
		return GamesPatchUserVotes(p, value, value2):andThen(function(p)
			local gameVote = object:getState().GameVotes[value]
			local newGameVotes = getNewGameVotes(gameVote, value3, value2)

			object:dispatch(SetGameVotes(value, newGameVotes.upVotes, newGameVotes.downVotes))
			object:dispatch(SetUserGameVotes(value, true, value2, ""))
			return Promise.resolve(p)
		end, function(networkingErrorToast)
			if isTooManyRequestsError(networkingErrorToast) then -- inferred equivalent call
				object:dispatch(
					SetUserGameVotes(value, false, value3, ReasonForNotVoteable.FloodCheckThresholdMet)
				)
				object:dispatch(setCurrentToastMessage({
					toastType = toastType.NetworkingError,
					toastMessage = "Feature.Toast.VoteError.FloodCheckThresholdMet",
				}))
				return Promise.reject(networkingErrorToast)
			elseif isPlayGameError(networkingErrorToast) then
				object:dispatch(SetUserGameVotes(value, false, value3, ReasonForNotVoteable.PlayGame))
				object:dispatch(setCurrentToastMessage({
					toastType = toastType.NetworkingError,
					toastMessage = "Feature.Toast.VoteError.PlayGame",
				}))
				return Promise.reject(networkingErrorToast)
			end
			object:dispatch(setNetworkingErrorToast(networkingErrorToast))
			return Promise.reject(networkingErrorToast)
		end)
	end)
end

function PatchUserVotes.GetPatchingStatus(p, p2)
	return PerformFetch.GetStatus(p, fetchKeymapper(p2)) -- inferred equivalent call
end

return PatchUserVotes