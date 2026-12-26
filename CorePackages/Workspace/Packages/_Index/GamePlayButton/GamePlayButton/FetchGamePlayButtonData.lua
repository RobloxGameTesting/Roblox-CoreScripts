local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local promiseUtilities = require(parent.AppCommonLib).Utils.PromiseUtilities
local retrievalStatus = require(parent.Http).Enum.RetrievalStatus
local GameDetailRodux = require(parent.GameDetailRodux)
local ApiFetchGameDetails = GameDetailRodux.GameDetails.ApiFetchGameDetails
local FetchGamePlayabilityAndProductInfo = GameDetailRodux.FetchGamePlayabilityAndProductInfo
local ApiFetchAgeRecommendations = GameDetailRodux.AgeRecommendations.ApiFetchAgeRecommendations
local fetchUserGameVotes = require(parent.GameVotesRodux).UserGameVotes.FetchUserGameVotes
local DataHydration = require(parent.DataHydration)
local NextDataExpirationTimeRodux = require(parent.NextDataExpirationTimeRodux)
local SetNextDataExpirationTime = NextDataExpirationTimeRodux.SetNextDataExpirationTime
local NextDataExpirationTimeReducer = NextDataExpirationTimeRodux.NextDataExpirationTimeReducer
local ExpirationTimeNamespace = NextDataExpirationTimeRodux.ExpirationTimeNamespace
local PlayabilityStatusEnum = require(parent.DiscoveryTypes).PlayabilityStatusEnum

local apiFetchShowAgeVerificationOverlay = require(parent.VoiceChat).AgeVerificationOverlay.ApiFetchShowAgeVerificationOverlay
local Promise = require(parent.Promise)

local FFlagLuaAppPlayButtonCoalescePlayabilityFetch = require(parent.SharedFlags).FFlagLuaAppPlayButtonCoalescePlayabilityFetch

local GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds = require(parent.SharedFlags).GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds

local RunService = game:GetService("RunService")

local FetchGamePlayButtonData = {}

local object = setmetatable({}, { __mode = "k" })

local function hasInFlightBatch(key, key2: string): boolean -- 1 equivalent call inferred from this helper
	local entry = object[key]
	return entry ~= nil and entry[key2] ~= nil
end

local function startInFlightBatch(key, key2: string)
	local v = object[key]
	if v == nil then
		v = {}
		object[key] = v
	end
	local v2 = v[key2]
	if v2 == nil then
		v2 = { count = 0, hadFailure = false }
		v[key2] = v2
	end
	v2.count += 1
end

local function finishInFlightBatch(key, key2: string, flag: boolean): boolean -- 1 equivalent call inferred from this helper
	local entry = object[key]
	local v = if entry then entry[key2] else nil
	if entry == nil or v == nil then
		return flag
	end
	v.count -= 1
	if not flag then
		v.hadFailure = true
	end
	if v.count > 0 then
		return false
	end
	entry[key2] = nil
	return not v.hadFailure
end

local function hasContentMaturity(p, key): boolean
	local ageRecommendation = p.AgeRecommendations and p.AgeRecommendations[key]
	if
		ageRecommendation
		and ageRecommendation.summary
		and ageRecommendation.summary.ageRecommendation
		and ageRecommendation.summary.ageRecommendation.contentMaturity
	then
		return true
	end
	local data = DataHydration.Game.getGameInfoStore(false).getGameInfo(key).data(false)
	return data ~= nil and data.contentMaturity ~= nil
end

local function shouldFetchAgeRecommendations(seconds, key, p): boolean -- 2 equivalent calls inferred from this helper
	return p == PlayabilityStatusEnum.ContextualPlayabilityAgeRecommendationParentalControls
		and not hasContentMaturity(seconds, key)
end

local function playButtonDataFetchPromises(p, object, key, flag, flag2: boolean?)
	local list = {}

	local fetchingStatus = ApiFetchGameDetails.GetFetchingStatus(object:getState(), key)
	if fetchingStatus ~= retrievalStatus.Fetching and (flag or object:getState().GameDetails[key] == nil) then
		table.insert(list, object:dispatch(ApiFetchGameDetails.Fetch(p, { key })))
	end

	local fetchingStatus2 = FetchGamePlayabilityAndProductInfo.GetFetchingStatus(object:getState(), key)

	if flag or flag2 or fetchingStatus2 == retrievalStatus.NotStarted or fetchingStatus2 == retrievalStatus.Failed then
		local promise = object:dispatch(FetchGamePlayabilityAndProductInfo.Fetch(p, key))
			:andThen(function(p2)
				if shouldFetchAgeRecommendations(object:getState(), key, p2) then -- inferred equivalent call
					return object:dispatch(ApiFetchAgeRecommendations.Fetch(p, key))
				end
				return Promise.resolve(p2)
			end)

		table.insert(list, promise)
	end

	if
		game:GetEngineFeature("VoiceChatSupported")
		and apiFetchShowAgeVerificationOverlay.GetFetchingStatus(object:getState(), key) ~= retrievalStatus.Fetching
		and (flag or object:getState().ShowAgeVerificationOverlay[key] == nil)
	then
		table.insert(
			list,
			object:dispatch(apiFetchShowAgeVerificationOverlay.Fetch(p, key))
		)
	end

	local fetchingStatus3 = fetchUserGameVotes.GetFetchingStatus(object:getState(), key)
	if fetchingStatus3 ~= retrievalStatus.Fetching and (flag or object:getState().UserGameVotes[key] == nil) then
		object:dispatch(fetchUserGameVotes.Fetch(p, key))
	end

	return list
end

function FetchGamePlayButtonData.IsLoading(p, key): boolean
	local fetchingStatus = ApiFetchGameDetails.GetFetchingStatus(p, key)

	if fetchingStatus == retrievalStatus.NotStarted or fetchingStatus == retrievalStatus.Fetching then
		return true
	end

	local fetchingStatus2 = FetchGamePlayabilityAndProductInfo.GetFetchingStatus(p, key)

	if fetchingStatus2 == retrievalStatus.NotStarted or fetchingStatus2 == retrievalStatus.Fetching then
		return true
	end
	local v = p.PlayabilityStatus and p.PlayabilityStatus[key]
	if v and shouldFetchAgeRecommendations(p, key, v.playabilityStatus) then -- inferred equivalent call
		local fetchingStatus3 = ApiFetchAgeRecommendations.GetFetchingStatus(p, key)

		if fetchingStatus3 == retrievalStatus.NotStarted or fetchingStatus3 == retrievalStatus.Fetching then
			return true
		end
	end

	if game:GetEngineFeature("VoiceChatSupported") then
		local fetchingStatus3 = apiFetchShowAgeVerificationOverlay.GetFetchingStatus(p, key)

		if fetchingStatus3 == retrievalStatus.NotStarted or fetchingStatus3 == retrievalStatus.Fetching then
			return true
		end
	end

	return false
end

function FetchGamePlayButtonData.Fetch(p, key: string, flag: boolean?)
	return function(object)
		local lastTime = tick()
		local v

		local entry = object:getState().Personalization[NextDataExpirationTimeReducer.key][ExpirationTimeNamespace.GameDetailPlayability]
		if entry then
			v = entry[key]
		end

		local flag2 = false
		if v == nil or v < lastTime then
			flag2 = true
		end

		if FFlagLuaAppPlayButtonCoalescePlayabilityFetch and hasInFlightBatch(object, key) and not flag then -- inferred equivalent call
			flag2 = false
		end

		local list = playButtonDataFetchPromises(p, object, key, flag2, flag)

		if #list > 0 then
			local warn2
			if _G.__TESTEZ_RUNNING_TEST__ or RunService:IsStudio() then
				warn2 = warn
			end

			if FFlagLuaAppPlayButtonCoalescePlayabilityFetch then
				startInFlightBatch(object, key)
			end

			local promise = promiseUtilities.Batch(list, warn2)
				:andThen(function(p)
					local failureCount = promiseUtilities.CountResults(p).failureCount
					local v2 = failureCount == 0
					if FFlagLuaAppPlayButtonCoalescePlayabilityFetch then
						v2 = finishInFlightBatch(object, key, failureCount == 0) -- inferred equivalent call
					end
					if v2 then
						lastTime = tick()
						v = math.floor(lastTime + GetFIntLuaAppThrottleRefreshPlayabilityIntervalSeconds())
						object:dispatch(
							SetNextDataExpirationTime(
								key,
								v,
								ExpirationTimeNamespace.GameDetailPlayability
							)
						)
					end
				end)
			return promise
		end
		return nil
	end
end

return FetchGamePlayButtonData