local TiltLoadingScreen = script:FindFirstAncestor("TiltLoadingScreen")
local parent = TiltLoadingScreen.Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local FFlagLoadingScreenSharedUniverseId = require(parent2.SharedFlags).FFlagLoadingScreenSharedUniverseId
local SignalsReact = require(parent2.SignalsReact)

local Constants = require(TiltLoadingScreen.Constants)

local FFlagTiltLoadingScreenCompactLandscapeKeyart = require(parent.Flags.FFlagTiltLoadingScreenCompactLandscapeKeyart)
local createTiltLoadingScreenModel = require(TiltLoadingScreen.Models.createTiltLoadingScreenModel)
local LoadingScreenTelemetry = require(parent.LoadingScreenTelemetry)

local Types = require(TiltLoadingScreen.Types)

local function useTiltLoadingScreenViewModel(p: number, vector: Vector2, p2: number?, getJoiningUniverseId)
	local tiltLoadingScreenModel = React.useMemo(function()
		return createTiltLoadingScreenModel(
			p,
			if FFlagLoadingScreenSharedUniverseId and getJoiningUniverseId then {
				getJoiningUniverseId = getJoiningUniverseId,
			} else nil,
			p2
		)
	end, { p, p2, getJoiningUniverseId })
	local signalState = SignalsReact.useSignalState(tiltLoadingScreenModel.getAssetInfo)
	local signalState2 = SignalsReact.useSignalState(tiltLoadingScreenModel.getUniverseId)
	local followUserId = SignalsReact.useSignalState(tiltLoadingScreenModel.getFollowUserId)
	local signalState3 = SignalsReact.useSignalState(tiltLoadingScreenModel.getIsAutoTranslated)
	local isSubjectToChinaPolicies = SignalsReact.useSignalState(tiltLoadingScreenModel.getIsSubjectToChinaPolicies)
	local status = SignalsReact.useSignalState(tiltLoadingScreenModel.getJoinState)
	local queuePosition = SignalsReact.useSignalState(tiltLoadingScreenModel.getQueuePosition)
	local queueTreatment = SignalsReact.useSignalState(tiltLoadingScreenModel.getQueueTreatment)
	local statusText = SignalsReact.useSignalState(tiltLoadingScreenModel.getServerStatusText)
	local ref = React.useRef(signalState3)
	local ref2 = React.useRef(false)

	React.useEffect(function()
		tiltLoadingScreenModel.start()
		return tiltLoadingScreenModel.destroy
	end, { tiltLoadingScreenModel })
	ref.current = signalState3
	ref2.current = not (signalState2 <= 0)
	React.useEffect(function()
		return function()
			if ref2.current and ref.current == nil then
				LoadingScreenTelemetry.countPlayerLocalizationChoiceNotReady()
			end
		end
	end, {})

	local onJoinNewServer = React.useCallback(function(p: number?)
		tiltLoadingScreenModel.logQueuedStateButtonClick("JoinNewServer", p)
		tiltLoadingScreenModel.launchExperience()
	end, { tiltLoadingScreenModel })
	local onAutoJoinNewServer = React.useCallback(function()
		tiltLoadingScreenModel.launchExperience()
	end, { tiltLoadingScreenModel })
	local onJoinTheLine = React.useCallback(function(p: number?)
		tiltLoadingScreenModel.logQueuedStateButtonClick("JoinTheLine", p)
	end, { tiltLoadingScreenModel })
	local onShowConnectionHealth = React.useCallback(function()
		tiltLoadingScreenModel.showConnectionHealth()
	end, { tiltLoadingScreenModel })
	local gameData = React.useMemo(function()
		if signalState then
			return {
				name = signalState.name or "",
				creator = signalState.creatorName or "",
				verified = signalState.creatorHasVerifiedBadge == true,
			}
		end
		return nil
	end, { signalState })

	local isMobile = math.min(vector.X, vector.Y) <= Constants.MOBILE_BREAKPOINT

	return {
		isMobile = isMobile,
		isCompactKeyart = FFlagTiltLoadingScreenCompactLandscapeKeyart and isMobile and vector.X > vector.Y,
		gameData = gameData,
		thumbnailUrl =
			if signalState2 > 0 then string.format("rbxthumb://type=GameIcon&id=%d&w=256&h=256", signalState2) else "",
		isAutoTranslated = signalState3,
		statusPanel = {
			status = status,
			statusText = statusText,
			queuePosition = queuePosition,
			queueTreatment = queueTreatment,
			followUserId = followUserId,
			isSubjectToChinaPolicies = isSubjectToChinaPolicies,
			onAutoJoinNewServer = onAutoJoinNewServer,
			onJoinNewServer = onJoinNewServer,
			onJoinTheLine = onJoinTheLine,
			onShowConnectionHealth = onShowConnectionHealth,
		},
	}
end

return useTiltLoadingScreenViewModel