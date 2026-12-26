local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local parent = GenericChallenges.Parent

local Players = game:GetService("Players")

local React = require(parent.React)

local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local AppBlox = require(parent.AppBlox)
local FullscreenPageWithSafeArea = AppBlox.FullscreenPageWithSafeArea

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local PersonaLivenessContainer = require(script.Parent.PersonaLivenessContainer)
local PersonaLivenessServiceWrapper = require(script.Parent.PersonaLivenessServiceWrapper)
local IdentityVerification = require(parent.IdentityVerification)
local QRDeepLinkDialog = IdentityVerification.QRDeepLinkDialog
local BiometricTypeEnum = require(script.Parent.Parent.Common.Enums).BiometricTypeEnum
local TelemetryReasons = require(script.Parent.Parent.Common.TelemetryReasons)

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppLogging = require(parent.RoactServiceTags).AppLogging
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local BiometricChallengeEvent = require(script.Parent.Parent.Common.BiometricChallengeEvent)
local ChallengeEventConstants = require(GenericChallenges.Utils.ChallengeEventConstants)
local GetFFlagEnhancedPersonaLivenessEvents = require(parent.SharedFlags).GetFFlagEnhancedPersonaLivenessEvents
local FFlagUseSignalsForUserAccess = require(parent.SharedFlags).FFlagUseSignalsForUserAccess

local useSignalState = require(parent.SignalsReact).useSignalState

local getUserAccessStore =
	if FFlagUseSignalsForUserAccess then require(parent.UserAccessStore).GetUserAccessStore else nil

local duration = game:DefineFastInt("PersonaLivenessV2QrPollDelaySec", 6)
local count = game:DefineFastInt("PersonaLivenessV2QrPollMaxRetries", 60)

local function defaultGetLocalUserId()
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return nil
	end
	return localPlayer.UserId
end

local function buildDeeplink(p: number): string -- 1 equivalent call inferred from this helper
	return "https://ro.blox.com/Ebh5"
		.. "?pid=QR_code&c=liveness_onelink"
		.. "&is_retargeting=false"
		.. "&af_dp="
		.. "roblox%3A%2F%2Fnavigation%2Faccount_unlock%3Fuser_id=" .. tostring(p) .. "&deep_link_value="
		.. "roblox%3A%2F%2Fnavigation%2Faccount_unlock%3Fuser_id=" .. tostring(p)
end

local function PersonaLivenessQRFlow(props)
	local dispatch = useDispatch()
	local roactService = useRoactService(AppLogging)
	local roactService2 = useRoactService(RoactNetworking)

	local v = if FFlagUseSignalsForUserAccess
		then useSignalState(getUserAccessStore(false).getUserAccessRestrictionDetail)
		else useSelector(function(p)
			return p.UserAccess and p.UserAccess.restrictionDetail
		end)

	local result = (props.getLocalUserId or defaultGetLocalUserId)()
	local deeplink = if result and result > 0 then buildDeeplink(result) else nil -- inferred equivalent call

	local localization = useLocalization({ prompt = "Feature.BiometricChallenge.Content.QRHelpPrompt" })
	local localization2 = useLocalization({
		title = "Feature.BiometricChallenge.Title.QRHandoff",
		description = "Feature.BiometricChallenge.Content.ScanQR",
		footer = {
			"Feature.BiometricChallenge.Content.QRHelpFull",
			prompt = "<b>" .. localization.prompt .. "</b>",
		},
	})

	local ref = React.useRef(false)

	local callback = React.useCallback(function(reason)
		if ref.current then
			return
		end
		ref.current = true
		props.onChallengeAbandoned("")
		if GetFFlagEnhancedPersonaLivenessEvents() then
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeAbandoned,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
				reason = reason,
			})
		else
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeAbandoned,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
			})
		end
	end, { roactService, props.challengeId, props.onChallengeAbandoned })

	local callback2 = React.useCallback(function(p: string, reason)
		if ref.current then
			return
		end
		ref.current = true
		props.onChallengeFailed(p)
		if GetFFlagEnhancedPersonaLivenessEvents() then
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInvalidated,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
				reason = reason,
			})
		else
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeInvalidated,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
			})
		end
	end, {})

	React.useEffect(function()
		if not deeplink then
			if GetFFlagEnhancedPersonaLivenessEvents() then
				callback2("MissingLocalUserId", TelemetryReasons.NullUserId)
			else
				callback2("MissingLocalUserId")
			end
		end
	end, { deeplink, callback2 })

	React.useEffect(function()
		if not deeplink or v ~= nil then
			return
		end
		if GetFFlagEnhancedPersonaLivenessEvents() then
			if ref.current then
				return
			end
			ref.current = true

			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeCompleted,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
				reason = TelemetryReasons.QRCompleted,
			})
			props.onChallengeAbandoned("")
		else
			callback()
		end
	end, {
		v,
		deeplink,
		callback,
		roactService,
		props.challengeId,
		props.onChallengeAbandoned,
	})

	React.useEffect(function()
		if not deeplink then
			return
		end

		if GetFFlagEnhancedPersonaLivenessEvents() then
			roactService:logRobloxTelemetryEvent(BiometricChallengeEvent, {}, {
				context = ChallengeEventConstants.ChallengeLifecycleEventConstants.ChallengeDisplayed,
				challengeId = props.challengeId,
				biometricType = BiometricTypeEnum.PersonaLiveness,
				reason = TelemetryReasons.QRDisplayed,
			})
		end

		local flag = false
		task.spawn(function()
			for _ = 1, count do
				task.wait(duration)
				if flag then
					return
				end
				if props.ApiFetchAccessStatus then
					dispatch(props.ApiFetchAccessStatus(roactService2))
				end
			end

			if not flag then
				if GetFFlagEnhancedPersonaLivenessEvents() then
					callback2("Timeout", TelemetryReasons.QRPollingTimeout)
				else
					callback2("Timeout")
				end
			end
		end)

		return function()
			flag = true
		end
	end, {})

	if not deeplink then
		return React.createElement(Loading, {
			size = IconSize.Medium,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		})
	end

	return React.createElement("ScreenGui", {
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 200,
		IgnoreGuiInset = true,
	}, {
		Overlay = React.createElement(
			FullscreenPageWithSafeArea,
			{ includeStatusBar = false, useFullScalePage = true },
			{
				FocusNavigableSurface = React.createElement(FocusNavigableSurfaceWrapper, {
					surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ModerationOverlay,
					isIsolated = true,
				}, {
					Dialog = React.createElement(QRDeepLinkDialog, {
						deeplink = deeplink,
						title = localization2.title,
						description = localization2.description,
						footer = localization2.footer,
						onClose = if GetFFlagEnhancedPersonaLivenessEvents()
							then function()
								callback(TelemetryReasons.QRUserAbandon)
							end
							else callback,
					}),
				}),
			}
		),
	})
end

local function PersonaLivenessContainerV2(props)
	if PersonaLivenessServiceWrapper.isAvailable() then
		return React.createElement(PersonaLivenessContainer, {
			challengeId = props.challengeId,
			onChallengeCompleted = props.onChallengeCompleted,
			onChallengeAbandoned = props.onChallengeAbandoned,
			onChallengeFailed = props.onChallengeFailed,
		})
	end

	return React.createElement(PersonaLivenessQRFlow, props)
end

return PersonaLivenessContainerV2