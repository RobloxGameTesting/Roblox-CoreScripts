local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local BuildContentRating = require(parent.DataHydration.BuildContentRating)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local ConfigurationActionTelemetry = require(BuildExperience.Telemetry.ConfigurationActionTelemetry)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)
local refreshPublishEligibility = require(BuildExperience.utils.refreshPublishEligibility)
local FFlagBuildExperienceActionOutcomeTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceActionOutcomeTelemetry)

local Action = ConfigurationActionTelemetry.Action
local Context = ConfigurationActionTelemetry.Context
local FailureReason = ConfigurationActionTelemetry.FailureReason

local reasons = {
	stale = FailureReason.Stale,
	forbidden = FailureReason.Forbidden,
	error = FailureReason.RequestFailed,
}

local attemptsByUniverseId = {}

local function startAcceptTelemetry(universeId: number)
	local v = { universeId = universeId }
	local attempt = (attemptsByUniverseId[universeId] or 0) + 1
	attemptsByUniverseId[universeId] = attempt
	local startTime = os.clock()
	ConfigurationActionTelemetry.sendClick(Action.AcceptSuggestedRating, v, Context.SuggestedRatingCard, {
		attempt = tostring(attempt),
	})
	return function(key, statusCode)
		local texts = {
			attempt = tostring(attempt),
			elapsedMs = tostring(math.max(0, math.round((os.clock() - startTime) * 1000))),
		}
		if key == "accepted" then
			attemptsByUniverseId[universeId] = nil
			ConfigurationActionTelemetry.sendSuccess(
				Action.AcceptSuggestedRating,
				v,
				Context.SuggestedRatingCard,
				texts
			)
		else
			ConfigurationActionTelemetry.sendFailure(Action.AcceptSuggestedRating, v, {
				reason = reasons[key],
				error = { response = { statusCode = statusCode } },
			}, Context.SuggestedRatingCard, texts)
		end
	end
end

local function useSuggestedContentRatingCardViewModel(current: number)
	local buildContentRatingStore = BuildContentRating.getBuildContentRatingStore(false)

	React.useEffect(function()
		local fn = buildContentRatingStore.watch(current)
		return function()
			fn()

			buildContentRatingStore.refresh(current)
		end
	end, { buildContentRatingStore, current })

	local rating = React.useMemo(function()
		return buildContentRatingStore.getRating(current)
	end, { buildContentRatingStore, current })
	local signalState = SignalsReact.useSignalState(rating.data)
	local signalState2 = SignalsReact.useSignalState(buildContentRatingStore.getIsAccepting)
	local signalState3 = SignalsReact.useSignalState(buildContentRatingStore.getIsForbidden)

	React.useEffect(function()
		if
			signalState ~= nil
			and signalState.state == "applied"
			and buildContentRatingStore.takeAppliedAfterAccept(current)
		then
			refreshPublishEligibility(current)
		end
	end, { signalState, buildContentRatingStore, current })

	local onAccept = React.useCallback(function()
		if signalState2[current] then
			return
		end
		buildContentRatingStore.accept(
			current,
			if FFlagBuildExperienceActionOutcomeTelemetry then startAcceptTelemetry(current) else nil
		)
	end, { buildContentRatingStore, current, signalState2 })

	local isReady = signalState3[current] ~= true
		and signalState ~= nil
		and (signalState.state == "ready" or signalState.state == "applying")
	if FFlagBuildExperienceActionOutcomeTelemetry then
		local state = if isReady and signalState ~= nil then signalState.state else nil

		local ref = React.useRef(nil)

		React.useEffect(function()
			if state ~= nil and ref.current ~= current then
				ref.current = current
				sendBuildExperienceEvent("SUGGESTED_RATING_CARD_SHOWN", { universeId = current }, {
					state = state,
					isInExperience = ConfigurationActionTelemetry.getIsInExperience(),
				})
			end
		end, { state, current })
	end
	return {
		displayName = if isReady and signalState ~= nil then signalState.displayName else nil,
		isAccepting = signalState2[current] == true or signalState ~= nil and signalState.state == "applying",
		onAccept = onAccept,
	}
end

return useSuggestedContentRatingCardViewModel