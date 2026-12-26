local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent

local Players = game:GetService("Players")

local AppLinking = require(parent.RoactServiceTags).AppLinking
local React = require(parent.React)
local Promise = require(parent.Promise)

local IDVApiProvider = require(parent.IdentityVerification).IDVApiProvider
local usePollIDVStatus = require(parent.IdentityVerification).usePollIDVStatus

local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local useNavigation = require(parent.Navigation).useNavigation
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local AppPage = require(parent.RobloxAppEnums).AppPage
local UrlUtils = require(AmpUpsell.Common.UrlUtils)

local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local FacialAgeEstimationServiceWrapper = require(script.Parent.FacialAgeEstimationServiceWrapper)
local FAEDirectLinkUpsell = require(script.Parent.FAEDirectLinkUpsell)
local FAEWithQRCodeUpsell = require(script.Parent.FAEWithQRCodeUpsell)
local FAEFailedModal = require(script.Parent.FAEFailedModal)
local FAELoadingModal = require(script.Parent.FAELoadingModal)

local AuthAnalytics = require(parent.AuthAnalytics)
local authMsgShown = AuthAnalytics.Events.authMsgShown
local authModalShown = AuthAnalytics.Events.authModalShown
local authFormInteraction = AuthAnalytics.Events.authFormInteraction

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking

local GetFFlagEnableRoactNetworkingForChallengeInteception = require(AmpUpsell.Flags.GetFFlagEnableRoactNetworkingForChallengeInteception)
local GetFFlagShowFAELoadingModal = require(AmpUpsell.Flags.GetFFlagShowFAELoadingModal)
local defineFastFlag = game:DefineFastFlag("EnableFAECancellationAnalytics", false)
local defineFastFlag2 = game:DefineFastFlag("EnableValidateFAEVerificationLink", false)
local GetFFlagMoveAmpUpsellOffNavigateDown = require(parent.SharedFlags).GetFFlagMoveAmpUpsellOffNavigateDown
local GetFFlagEnableWebAmpWizardForFAEHandoff = require(AmpUpsell.Flags.GetFFlagEnableWebAmpWizardForFAEHandoff)
local GetFFlagEnableFAEQRCodeHandoff = require(AmpUpsell.Flags.GetFFlagEnableFAEQRCodeHandoff)
local LoggingUtils = require(AmpUpsell.Common.LoggingUtils)
local logEventOnceIfEnabled = LoggingUtils.logEventOnceIfEnabled

local delay = game:DefineFastInt("FAEWithCallbackPollDelay", 2)
local retries = game:DefineFastInt("FAEWithCallbackPollMaxRetries", 5)

local delay2 = game:DefineFastInt("FAEBackgroundOnlyPollDelay", 15)
local retries2 = game:DefineFastInt("FAEBackgroundOnlyPollMaxRetries", 40)

local delay3 = game:DefineFastInt("FAEWithWebViewCallbackPollDelay", 2)
local retries3 = game:DefineFastInt("FAEWithWebViewCallbackPollMaxRetries", 15)

local function FAEUpsellContainer()
	local navigation = useNavigation()
	local dispatch = useDispatch()
	local roactService = useRoactService(RoactNetworking)

	local appPolicy = useAppPolicy(function(p)
		return p.getHasWebViewSupportForFAE()
	end)

	local param = navigation.getParam("extraProps")
	local entryPointEventCtx = param.entryPointEventCtx
	local metadata = param.metadata
	local skipFacialAgeEstimationWebLinkModal = param.skipFacialAgeEstimationWebLinkModal

	local roactService2 = useRoactService(AppLinking)

	local onSuccess = param.onSuccess
	local onCancel = param.onCancel
	local onFailure = param.onFailure
	local onRetry = param.onRetry

	local fFlagEnableFAEQRCodeHandoff = appPolicy and GetFFlagEnableFAEQRCodeHandoff()

	local state, setState = React.useState(false)
	local webLink, setWebLink = React.useState(nil)
	local appsFlyerLink, setAppsFlyerLink = React.useState(nil)
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState(false)

	local sessionId = metadata and metadata.sessionId or ""
	local sessionId2, setSessionId = React.useState(sessionId)

	local callback = React.useCallback(function(p)
		authModalShown(entryPointEventCtx, p, "faeFailed")
		setState(true)
	end, { entryPointEventCtx })

	local callback2 = React.useCallback(function(p)
		authFormInteraction(entryPointEventCtx, p, "faeCancelled")
		onCancel()
	end, { onCancel, entryPointEventCtx })

	local callback3 = React.useCallback(function(p)
		authMsgShown(entryPointEventCtx, p, "faeSuccess")
		onSuccess()
	end, { onSuccess, entryPointEventCtx })

	local callback4 = React.useCallback(function(detail, callback)
		if GetFFlagMoveAmpUpsellOffNavigateDown() then
			navigation.push(AppPage.GenericWebPage, {
				detail = detail,
				extraProps = {
					title = "",
					onClose = function()
						callback()
					end,
				},
			})
		else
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
		end
	end, { GetFFlagMoveAmpUpsellOffNavigateDown() and navigation or dispatch })

	local result = React.useMemo(function()
		if FacialAgeEstimationServiceWrapper.isAvailable() then
			return {
				delay = delay,
				retries = retries,
			}
		end
		if fFlagEnableFAEQRCodeHandoff then
			return {
				delay = delay2,
				retries = retries2,
			}
		end
		if appPolicy and not GetFFlagEnableWebAmpWizardForFAEHandoff() then
			return {
				delay = delay3,
				retries = retries3,
			}
		end
		return {
			delay = delay2,
			retries = retries2,
		}
	end, { appPolicy, fFlagEnableFAEQRCodeHandoff })

	local pollIDVStatus, fn = usePollIDVStatus({
		delay = result.delay,
		retries = result.retries,
	})

	local callback5 = React.useCallback(
		function(data, p)
			local sessionIdentifier = data.sessionIdentifier
			local verificationLink = data.verificationLink
			local sessionToken = data.sessionToken

			if FacialAgeEstimationServiceWrapper.isAvailable() then
				authModalShown(entryPointEventCtx, p, "nativeFae")
				setState2(true)
				return FacialAgeEstimationServiceWrapper.startFlow(sessionIdentifier, sessionToken)
			elseif fFlagEnableFAEQRCodeHandoff then
				setState2(false)
				authModalShown(entryPointEventCtx, p, "faeQRCodeHandoff")
				local userId = tostring(Players.LocalPlayer and Players.LocalPlayer.UserId or 0)

				local text = "roblox%3A%2F%2Fnavigation%2Famp_wizard%3Ffeature_name=TriggerFacialAgeEstimationRecourse%26namespace=account_identity%252FAgeCheck%26entry_point="
					.. entryPointEventCtx .. "%26user_id=" .. userId
				setAppsFlyerLink(
					"https://ro.blox.com/Ebh5"
						.. "?pid=QR_code&c=fae_onelink"
						.. "&is_retargeting=false"
						.. "&af_dp=" .. text .. "&deep_link_value=" .. text
				)
				return Promise.resolve(sessionIdentifier)
			elseif GetFFlagEnableWebAmpWizardForFAEHandoff() then
				authModalShown(entryPointEventCtx, p, "webHandoffFAE")
				setState2(false)

				setWebLink(
					UrlUtils.buildAmpWizardUrl(
						"TriggerAgeVerifyRecourse",
						"social%2FUpsells",
						entryPointEventCtx,
						"my%2Faccount"
					)
				)

				return Promise.resolve(sessionIdentifier)
			end

			if defineFastFlag2 and (not verificationLink or verificationLink == "") then
				return Promise.reject("Invalid verification link")
			end

			authModalShown(entryPointEventCtx, p, "noNativeFae")
			setState2(false)

			if appPolicy then
				return Promise.new(function(resolve)
					local function fn()
						resolve(sessionIdentifier)
					end

					callback4(verificationLink, fn)
				end)
			end
			if skipFacialAgeEstimationWebLinkModal then
				roactService2:openURL(verificationLink)
			else
				setWebLink(verificationLink)
			end
			return Promise.resolve(sessionIdentifier)
		end,
		{
			entryPointEventCtx,
			appPolicy,
			callback4,
			setState2,
			skipFacialAgeEstimationWebLinkModal,
			roactService2,
			fFlagEnableFAEQRCodeHandoff,
		}
	)

	React.useEffect(function()
		local currentSessionId = sessionId
		if GetFFlagEnableRoactNetworkingForChallengeInteception() then
			logEventOnceIfEnabled("start_verification_init")
			IDVApiProvider.startVerificationWithWrappedNetworking(roactService, { ageEstimation = true }):andThen(function(p)
				currentSessionId = `{currentSessionId}_{p.sessionIdentifier}`
				setSessionId(currentSessionId)
				logEventOnceIfEnabled("start_verification_end")
				return p
			end)
				:andThen(function(p)
					logEventOnceIfEnabled("persona_flow_init")
					return callback5(p, currentSessionId)
				end)
				:andThen(function(p)
					logEventOnceIfEnabled("persona_flow_end")
					setState3(true)
					logEventOnceIfEnabled("status_polling_init")
					return pollIDVStatus(p)
				end)
				:andThen(function()
					logEventOnceIfEnabled("status_polling_end")
					return callback3(currentSessionId)
				end)
				:catch(function(err)
					logEventOnceIfEnabled("status_polling_end")

					if defineFastFlag and err and err.resultType == Enum.FacialAgeEstimationResultType.Cancel then
						callback2(currentSessionId)
					else
						callback(currentSessionId)
					end
				end)

			return function()
				fn()
			end
		end
		IDVApiProvider.startVerification({ ageEstimation = true }):andThen(function(p)
			currentSessionId = `{currentSessionId}_{p.sessionIdentifier}`
			setSessionId(currentSessionId)
			return p
		end)
			:andThen(function(p)
				return callback5(p, currentSessionId)
			end)
			:andThen(function(p)
				setState3(true)
				return pollIDVStatus(p)
			end)
			:andThen(function()
				return callback3(currentSessionId)
			end)
			:catch(function(err)
				if defineFastFlag and err and err.resultType == Enum.FacialAgeEstimationResultType.Cancel then
					callback2(currentSessionId)
				else
					callback(currentSessionId)
				end
			end)

		return function()
			fn()
		end
	end, {})

	if state then
		return React.createElement(FAEFailedModal, {
			sessionId = sessionId2,
			entryPointEventCtx = entryPointEventCtx,
			onClose = onFailure,
			onRetry = onRetry,
		})
	end

	if appsFlyerLink then
		return React.createElement(FAEWithQRCodeUpsell, {
			appsFlyerLink = appsFlyerLink,
			sessionId = sessionId2,
			entryPointEventCtx = entryPointEventCtx,
			onCancel = onCancel,
		})
	end

	if webLink then
		return React.createElement(FAEDirectLinkUpsell, {
			sessionId = sessionId2,
			entryPointEventCtx = entryPointEventCtx,
			webLink = webLink,
			onCancel = onCancel,
		})
	end

	if GetFFlagShowFAELoadingModal() and state3 and not state2 then
		return React.createElement(FAELoadingModal, {
			sessionId = sessionId2,
			entryPointEventCtx = entryPointEventCtx,
			onCancel = onCancel,
		})
	end

	return React.createElement(Loading, {
		size = IconSize.Medium,
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	})
end

return FAEUpsellContainer