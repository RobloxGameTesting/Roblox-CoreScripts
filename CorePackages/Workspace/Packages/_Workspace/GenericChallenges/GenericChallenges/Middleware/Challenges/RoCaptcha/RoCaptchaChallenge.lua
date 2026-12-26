local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent.React)

local RoCaptchaChallengeView = require(script.Parent.RoCaptchaChallengeView)
local RoCaptchaChallengeEvent = require(script.Parent.RoCaptchaChallengeEvent)
local RoCaptchaChallengeContext = require(script.Parent.RoCaptchaChallengeContext)
local ChallengeMetadata = require(GenericChallenges.Types.ChallengeMetadata)

local ExperienceService = require(parent.ExperienceService).ExperienceService
local default = require(parent.LoggingProtocol).default

local function RoCaptchaChallenge(props)
	local experienceService = props.experienceService or ExperienceService
	local desiredPlaceId = props.desiredPlaceId or game.PlaceId
	local logging = props.logging or default

	local challengeId = props.challengeId

	local challengePlaceId = React.useMemo(function(): number?
		local challengeMetadata = props.challengeMetadata
		return if challengeMetadata then tonumber(challengeMetadata.challengePlaceId) else nil
	end, { props.challengeMetadata })

	local ref = React.useRef(props.onChallengeFailed)
	ref.current = props.onChallengeFailed
	local ref2 = React.useRef(props.onChallengeAbandoned)
	ref2.current = props.onChallengeAbandoned
	local ref3 = React.useRef(props.onChallengeLoaded)
	ref3.current = props.onChallengeLoaded

	local callback = React.useCallback(function(context)
		logging:logRobloxTelemetryEvent(RoCaptchaChallengeEvent, {}, {
			context = context,
			challengeId = challengeId,
			challengePlaceId = challengePlaceId,
		})
	end, { logging, challengeId, challengePlaceId })

	React.useEffect(function()
		callback(RoCaptchaChallengeContext.ChallengeInitialized)
		if challengePlaceId == nil then
			callback(RoCaptchaChallengeContext.ChallengeInvalidated)
			if ref3.current then
				ref3.current(false)
			end
			if ref.current then
				ref.current()
			end
		else
			callback(RoCaptchaChallengeContext.ChallengeDisplayed)
			if ref3.current then
				ref3.current(true)
			end
		end
	end, { callback, challengePlaceId })

	local onJoin = React.useCallback(function()
		callback(RoCaptchaChallengeContext.ChallengeLaunched)

		experienceService:LaunchExperience({
			placeId = challengePlaceId,
			launchData = HttpService:JSONEncode({
				challengeId = challengeId,
				desiredPlaceId = desiredPlaceId,
			}),
		}, "RoCaptchaChallenge")
	end, { callback, experienceService, challengeId, challengePlaceId, desiredPlaceId })

	local onAbandon = React.useCallback(function()
		callback(RoCaptchaChallengeContext.ChallengeAbandoned)
		if ref2.current then
			ref2.current()
		end
	end, { callback })

	if challengePlaceId == nil then
		return nil
	end

	return React.createElement(RoCaptchaChallengeView, {
		onJoin = onJoin,
		onAbandon = onAbandon,
		waitForFrame = props.waitForFrame,
	})
end

return RoCaptchaChallenge