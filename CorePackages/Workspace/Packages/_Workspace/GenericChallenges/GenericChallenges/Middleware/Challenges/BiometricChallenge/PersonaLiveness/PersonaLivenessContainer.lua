local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent.React)
local Promise = require(parent.Promise)

local AppPage = require(parent.RobloxAppEnums).AppPage
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local IdentityVerification = require(parent.IdentityVerification)
local IDVApiProvider = IdentityVerification.IDVApiProvider
local usePollIDVStatus = IdentityVerification.usePollIDVStatus

local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local PersonaLivenessServiceWrapper = require(script.Parent.PersonaLivenessServiceWrapper)
local PersonaLivenessHosted = require(script.Parent.PersonaLivenessHosted)
local BiometricTypeEnum = require(script.Parent.Parent.Common.Enums).BiometricTypeEnum
local TelemetryReasons = require(script.Parent.Parent.Common.TelemetryReasons)

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppLogging = require(parent.RoactServiceTags).AppLogging
local BiometricChallengeEvent = require(script.Parent.Parent.Common.BiometricChallengeEvent)
local ChallengeEventConstants = require(GenericChallenges.Utils.ChallengeEventConstants)
local GetFFlagEnhancedPersonaLivenessEvents = require(parent.SharedFlags).GetFFlagEnhancedPersonaLivenessEvents

local delay = game:DefineFastInt("LivenessWithCallbackPollDelay", 2)
local retries = game:DefineFastInt("LivenessWithCallbackPollMaxRetries", 5)

local delay2 = game:DefineFastInt("LivenessBackgroundOnlyPollDelay", 6)
local retries2 = game:DefineFastInt("LivenessBackgroundOnlyPollMaxRetries", 30)

local function PersonaLivenessContainer(props)
	local dispatch = useDispatch()

	local appPolicy = useAppPolicy(function(p)
		return p.getHasWebViewSupportForFAE()
	end)

	local roactService = useRoactService(AppLogging)
	local webLink, setWebLink = React.useState(nil)

	local ref = React.useRef("Persona")
	local ref2 = React.useRef(nil)

	local callback = React.useCallback(function(p: string, reason)
		props.onChallengeFailed(p)
		if GetFFlagEnhancedPersonaLivenessEvents() then
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInvalidated,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
				reason = reason,
				inquiryId = ref2.current,
			})
		else
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInvalidated,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
			})
		end
	end, { roactService, props.challengeId, props.onChallengeFailed })

	local callback2 = React.useCallback(function()
		props.onChallengeAbandoned("")
		if GetFFlagEnhancedPersonaLivenessEvents() then
			local userAbandon
			if ref.current == "Hosted" then
				userAbandon = TelemetryReasons.HostedUserAbandon
			else
				userAbandon = TelemetryReasons.PersonaUserAbandon
			end
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeAbandoned,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
				reason = userAbandon,
				inquiryId = ref2.current,
			})
		else
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeAbandoned,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
			})
		end
	end, { roactService, props.challengeId, props.onChallengeAbandoned })

	local callback3 = React.useCallback(function()
		props.onChallengeCompleted(HttpService:JSONEncode({
			biometricType = BiometricTypeEnum.PersonaLiveness,
		}))
		if GetFFlagEnhancedPersonaLivenessEvents() then
			local completed
			if ref.current == "Hosted" then
				completed = TelemetryReasons.HostedCompleted
			else
				completed = TelemetryReasons.PersonaCompleted
			end
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeCompleted,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
				reason = completed,
				inquiryId = ref2.current,
			})
		else
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeCompleted,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
			})
		end
	end, { roactService, props.challengeId, props.onChallengeCompleted })

	local callback4 = React.useCallback(function(detail, callback)
		local v = {
			name = AppPage.GenericWebPage,
			detail = detail,
			extraProps = {
				title = "",
				onClose = function()
					callback()
				end,
			},
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
	end, { dispatch })

	local result = React.useMemo(function()
		if PersonaLivenessServiceWrapper.isAvailable() or appPolicy then
			return {
				delay = delay,
				retries = retries,
			}
		end
		return {
			delay = delay2,
			retries = retries2,
		}
	end)

	local pollIDVStatus, fn = usePollIDVStatus({
		delay = result.delay,
		retries = result.retries,
	})

	local callback5 = React.useCallback(function(data)
		local sessionIdentifier = data.sessionIdentifier
		local sessionToken = data.sessionToken

		ref2.current = sessionIdentifier

		if PersonaLivenessServiceWrapper.isAvailable() then
			ref.current = "Persona"
			if GetFFlagEnhancedPersonaLivenessEvents() then
				roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
					context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeDisplayed,
					challengeId = props.challengeId,
					biometricType = BiometricTypeEnum.PersonaLiveness,
					reason = TelemetryReasons.PersonaDisplayed,
					inquiryId = sessionIdentifier,
				})
			end
			return PersonaLivenessServiceWrapper.startFlow(sessionIdentifier, sessionToken)
		elseif appPolicy then
			ref.current = "Hosted"
			if GetFFlagEnhancedPersonaLivenessEvents() then
				roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
					context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeDisplayed,
					challengeId = props.challengeId,
					biometricType = BiometricTypeEnum.PersonaLiveness,
					reason = TelemetryReasons.HostedDisplayed,
					inquiryId = sessionIdentifier,
				})
			end
			return Promise.new(function(resolve)
				local function fn()
					resolve(sessionIdentifier)
				end

				callback4(data.verificationLink, fn)
			end)
		end
		ref.current = "Hosted"
		if GetFFlagEnhancedPersonaLivenessEvents() then
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeDisplayed,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
				reason = TelemetryReasons.HostedDisplayed,
				inquiryId = sessionIdentifier,
			})
		end

		setWebLink(data.verificationLink)
		return Promise.resolve(sessionIdentifier)
	end, { appPolicy, callback4, roactService, props.challengeId })

	React.useEffect(function()
		IDVApiProvider.startLivenessVerification()
			:andThen(function(p)
				return p
			end)
			:andThen(function(p)
				return callback5(p)
			end)
			:andThen(function(p)
				return pollIDVStatus(p)
			end)
			:andThen(function()
				return callback3()
			end)
			:catch(function(err)
				if err and err.resultType == Enum.FacialAgeEstimationResultType.Cancel then
					callback2()
				elseif GetFFlagEnhancedPersonaLivenessEvents() then
					local v
					if err and err.sessionStatus ~= nil then
						v = if ref.current == "Hosted"
							then TelemetryReasons.HostedPollingTimeout
							else TelemetryReasons.PersonaPollingTimeout
					else
						v = TelemetryReasons.StartLivenessFailed
					end

					callback("Persona error", v)
				else
					callback("Persona error")
				end
			end)

		return function()
			fn()
		end
	end, {})

	if webLink then
		return React.createElement(PersonaLivenessHosted, {
			sessionId = "",
			webLink = webLink,
			onCancel = function()
				callback2()
			end,
		})
	end

	return React.createElement(Loading, {
		size = IconSize.Medium,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	})
end

return PersonaLivenessContainer