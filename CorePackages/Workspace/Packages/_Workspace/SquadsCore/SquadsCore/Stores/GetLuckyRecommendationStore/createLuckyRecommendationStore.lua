local HttpService = game:GetService("HttpService")

local SquadsCore = script:FindFirstAncestor("SquadsCore")
local parent = SquadsCore.Parent

local Signals = require(parent.Signals)

local getLuckyRecommendation = require(SquadsCore.NetworkRequests).getLuckyRecommendation
local SquadLuckyRecommendationError = require(SquadsCore.Enums.SquadLuckyRecommendationError)
local SquadLuckyRecommendationPhase = require(SquadsCore.Enums.SquadLuckyRecommendationPhase)
local SquadLuckyRecommendationRevealType = require(SquadsCore.Enums.SquadLuckyRecommendationRevealType)
local Types = require(SquadsCore.Types)

local function createLuckyRecommendationStore()
	local signal, fn = Signals.createSignal({ phase = SquadLuckyRecommendationPhase.Idle })

	local luckyRecommendation
	local currentState

	local function cancelFetch() -- 2 equivalent calls inferred from this helper
		if luckyRecommendation then
			luckyRecommendation()
			luckyRecommendation = nil
		end
	end

	local function fn2(pickRequestId: string, squadId: string)
		cancelFetch() -- inferred equivalent call
		local state = {
			pickRequestId = pickRequestId,
			squadId = squadId,
			revealType = SquadLuckyRecommendationRevealType.Default,
			result = nil,
		}
		currentState = state
		fn({ phase = SquadLuckyRecommendationPhase.Rolling })

		luckyRecommendation = getLuckyRecommendation(pickRequestId, function(recommendation)
			luckyRecommendation = nil
			state.result = { isSuccess = true, recommendation = recommendation }
		end, function(err)
			luckyRecommendation = nil
			state.result = { isSuccess = false, error = err }
		end)
	end

	local function startRoll(squadId: string, flag: boolean?)
		if flag and currentState ~= nil and currentState.squadId == squadId then
			local result = signal(false)
			if result.phase == SquadLuckyRecommendationPhase.Revealed then
				currentState.revealType = SquadLuckyRecommendationRevealType.Restored
				return
			elseif currentState.result ~= nil and currentState.result.isSuccess then
				currentState.revealType = SquadLuckyRecommendationRevealType.Preloaded
				return
			end
		end
		local guid = HttpService:GenerateGUID(false)
		fn2(guid, squadId)
	end

	local function endRoll()
		if signal(false).phase ~= SquadLuckyRecommendationPhase.Rolling then
			return
		end
		cancelFetch() -- inferred equivalent call
		local result = if currentState ~= nil then currentState.result else nil
		if result == nil then
			fn({
				phase = SquadLuckyRecommendationPhase.Errored,
				error = SquadLuckyRecommendationError.Timeout,
			})
		elseif result.isSuccess then
			fn({
				phase = SquadLuckyRecommendationPhase.Revealed,
				recommendation = result.recommendation,
			})
		else
			fn({
				phase = SquadLuckyRecommendationPhase.Errored,
				error = result.error,
			})
		end
	end

	local function getAnalyticsContext()
		return {
			pickRequestId = if currentState then currentState.pickRequestId else nil,
			revealType = if currentState then currentState.revealType else nil,
		}
	end

	return {
		getState = signal,
		getAnalyticsContext = getAnalyticsContext,
		startRoll = startRoll,
		endRoll = endRoll,
		cancelFetch = cancelFetch,
	}
end

return createLuckyRecommendationStore