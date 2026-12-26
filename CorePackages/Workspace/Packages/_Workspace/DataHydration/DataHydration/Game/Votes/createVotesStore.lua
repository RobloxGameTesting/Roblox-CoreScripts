local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Cryo = require(parent.Cryo)
local Dash = require(parent.Dash)
local Signals = require(parent.Signals)

local HttpService = game:GetService("HttpService")
local createDataCache = require(DataHydration.createDataCache)
local createDataResolver = require(DataHydration.createDataResolver)
local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local VotesStoreTypes = require(script.Parent.VotesStoreTypes)
local VotesUtils = require(script.Parent.VotesUtils)
local DiscoveryUtils = require(parent.DiscoveryUtils)
local StatusCodes = require(parent.Http).StatusCodes
local logResponseError = DiscoveryUtils.logResponseError
local DiscoveryEventErrorLogger = DiscoveryUtils.DiscoveryEventErrorLogger
local fetchVotes = require(script.Parent.fetchVotes)
local fetchUserVote = require(script.Parent.fetchUserVote)
local requestUserVoteUpdate = require(script.Parent.requestUserVoteUpdate)
local SharedFlags = require(parent.SharedFlags)
local ReasonNotVoteable = VotesStoreTypes.ReasonNotVoteable

local FFlagLuaAppInExperienceDetailsPrompt = require(parent.SharedFlags).FFlagLuaAppInExperienceDetailsPrompt
local FFlagLuaAppDataHydrationUpdateItem = SharedFlags.FFlagLuaAppDataHydrationUpdateItem

local getGameInfoStore = require(DataHydration.Game.GameInfo.getGameInfoStore)

local defineFastInt = game:DefineFastInt("USER_VOTE_CACHE_TTL_SECONDS", 600)

local function createVotesStore()
	local dataCache = createDataCache()
	local dataResolver = createDataResolver({
		cache = dataCache,
		fetchFn = function(p)
			local keys = Dash.keys(p)
			return fetchVotes(keys)
				:andThen(function(data)
					if not data then
						error("No response")
					end
					if not data.responseBody or not data.responseBody.data then
						if FFlagLuaAppInExperienceDetailsPrompt then
							error(`Response Code: {data.responseCode}`)
						else
							error(`Response Code: {data.reponseCode}`)
						end
					end

					local dict = {}
					local data2 = data.responseBody.data
					Dash.forEach(data2, function(data)
						local rating
						local upVotes = data.upVotes
						local downVotes = data.downVotes
						if typeof(upVotes) == "number" and typeof(downVotes) == "number" then
							rating = VotesUtils.calculateRating(upVotes, downVotes)
						end
						dict[tostring(data.id)] = {
							upVotes = upVotes,
							downVotes = downVotes,
							rating = rating,
						}
					end)

					return dict
				end)
				:catch(function(err)
					error(`Error requesting votes: {err}`)
				end)
		end,
	})

	local dataCache2 = createDataCache(defineFastInt)

	local dataResolver2 = createDataResolver({
		cache = dataCache2,
		logError = function(message)
			logResponseError("v1/games/votes/user", message)
		end,
		fetchFn = function(universeId: string, _)
			return fetchUserVote(universeId):andThen(function(p)
				local responseBody = p.responseBody
				local userVoteResponseValidator = VotesStoreTypes.userVoteResponseValidator(responseBody)
				if not userVoteResponseValidator then
					DiscoveryEventErrorLogger.reportError("createVotesStore", "Invalid user vote response", {
						universeId = universeId,
						responseBody = responseBody,
					})
					error({ StatusCode = p.responseCode })
				end
				return responseBody
			end)
		end,
		supportsMultiGet = false,
		supportsMutations = true,
	})

	local function updateUserVote(universeId: string, userVote: boolean?)
		local signal, fn = Signals.createSignal(nil)

		local optimisticCachedItem, v = dataResolver2.getOptimisticCachedItem(universeId)
		local data = optimisticCachedItem and optimisticCachedItem.data(false)
		local userVote2 = if data then data.userVote else nil

		local item = dataCache.getItem(universeId)
		local data2 = item and item.data(false)
		if not v and data and not data.canVote then
			fn({
				type = "error",
				reasonForNotVoteable = data.reasonForNotVoteable,
			})
			return signal
		end
		local v2 = { userVote = if userVote == nil then Cryo.None else userVote }
		dataResolver2.setMutation(universeId, v2)

		if data2 then
			local upVotes = data2.upVotes + ((userVote == true and 1 or 0) - (userVote2 == true and 1 or 0))
			local downVotes = data2.downVotes + ((userVote == false and 1 or 0) - (userVote2 == false and 1 or 0))
			upVotes = math.max(0, upVotes)
			downVotes = math.max(0, downVotes)
			local rating = VotesUtils.calculateRating(upVotes, downVotes)
			local v3 = {
				upVotes = upVotes,
				downVotes = downVotes,
				rating = rating,
			}
			dataCache.updateItem(universeId, v3)
		end

		local gameInfoStore = getGameInfoStore(false)
		local result = gameInfoStore.applyVoteChange(universeId, userVote2, userVote)

		requestUserVoteUpdate(universeId, userVote)
			:andThen(function(_)
				dataResolver2.commitMutation(universeId)
				fn({
					type = "success",
					userVote = userVote,
				})
			end)
			:catch(function(data)
				dataResolver2.clearMutation(universeId)

				if data2 then
					dataCache.updateItem(universeId, data2)
				end

				if result then
					local gameInfoStore = getGameInfoStore(false)
					gameInfoStore.updateGameInfo(universeId, result)
				end

				local statusCode = if type(data) == "table" and data.StatusCode then data.StatusCode else nil

				local reasonForNotVoteable
				if statusCode then
					local success, result2 = pcall(function()
						return HttpService:JSONDecode(data.Body)
					end)
					if success and result2 and result2.errors then
						for _, err in ipairs(result2.errors) do
							if err.code == VotesStoreTypes.PLAY_GAME_ERROR_CODE then
								reasonForNotVoteable = ReasonNotVoteable.PlayGame
							end
						end
					end

					if statusCode == StatusCodes.TOO_MANY_REQUESTS then
						reasonForNotVoteable = ReasonNotVoteable.FloodCheckThresholdMet
					end
				end

				fn({
					type = "error",
					reasonForNotVoteable = reasonForNotVoteable,
				})

				local statusMessage = if type(data) == "table" and data.StatusMessage then data.StatusMessage else nil
				DiscoveryEventErrorLogger.reportError("updateUserVote", "Error updating user vote", {
					universeId = universeId,
					statusCode = statusCode,
					statusMessage = statusMessage,
				})
				logResponseError("v1/games/votes/user-votes", { StatusCode = statusCode })
			end)
		return signal
	end

	local function updateVoteItems(items)
		local dict = {}
		for k, item in items do
			dict[k] = {
				upVotes = item.upVotes,
				downVotes = item.downVotes,
				rating = VotesUtils.calculateRating(item.upVotes, item.downVotes),
			}
		end

		dataCache.updateItems(dict)
	end

	local function clear()
		dataCache.clear()
		dataResolver.clear()
		dataCache2.clear()
		dataResolver2.clear()
	end

	local function dispose()
		dataCache.dispose()
		dataResolver.dispose()
		dataResolver2.dispose()
	end

	return {
		fetchVote = dataResolver.fetchItem,
		fetchVotes = dataResolver.fetchItems,
		getVote = dataResolver.getCachedItem,
		getVotes = dataResolver.getCachedItems,
		getAndFetchVote = dataResolver.getAndFetchItem,
		getAndFetchVotes = dataResolver.getAndFetchItems,

		fetchUserVote = dataResolver2.fetchItem,
		fetchUserVotes = dataResolver2.fetchItems,
		getUserVote = dataResolver2.getOptimisticCachedItem,
		getUserVotes = dataResolver2.getOptimisticCachedItems,
		getAndFetchUserVote = dataResolver2.getOptimisticAndFetchItem,
		getAndFetchUserVotes = dataResolver2.getOptimisticAndFetchItems,
		updateUserVote = updateUserVote,
		updateVoteItem = if FFlagLuaAppDataHydrationUpdateItem
			then function(p: string, downVotes: number, upVotes: number)
				dataCache.updateItem(p, {
					downVotes = downVotes,
					upVotes = upVotes,
					rating = VotesUtils.calculateRating(upVotes, downVotes),
				})
			end
			else nil,

		updateVoteItems = updateVoteItems,
		updateUserVoteItem = if FFlagLuaAppDataHydrationUpdateItem then dataCache2.updateItem else nil,
		updateUserVoteItems = dataCache2.updateItems,

		clear = clear,
		dispose = dispose,
	}
end

return createVotesStore