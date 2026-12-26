local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local React = require(parent.React)
local Promise = require(parent.Promise)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading
local useLocalization = require(parent.Localization).Hooks.useLocalization
local AppScreens = require(AmpUpsell.Common.AppScreens)
local IDVWithQRCodeUpsell = require(script.Parent.IDVWithQRCodeUpsell)
local IDVApiProvider = require(parent.IdentityVerification).IDVApiProvider
local GetFStringBiometricPrivacyPolicyLink = require(AmpUpsell.Flags.GetFStringBiometricPrivacyPolicyLink)
local GetFIntIDVPollDelay = require(parent.IdentityVerification).GetFIntIDVPollDelay
local GetFIntIDVMaxRetries = require(parent.IdentityVerification).GetFIntIDVMaxRetries
local useNavigation = require(parent.Navigation).useNavigation
local Enums = require(AmpUpsell.Common.Enums)
local IDVStep = Enums.IDVStep
local idvSessionStatusEnum = require(parent.IdentityVerification).Enums.IDVSessionStatusEnum
local ActionStatusEnum = Enums.ActionStatusEnum
local IDVErrorScreen = require(script.Parent.IDVErrorScreen)
local LocalizationStrings = require(AmpUpsell.Common.LocalizationStrings)
local idvErrorScreenStrings = LocalizationStrings.idvErrorScreenStrings
local idvWithQRCodeUpsellStrings = LocalizationStrings.idvWithQRCodeUpsellStrings
local IDVDirectLinkUpsell = require(script.Parent.IDVDirectLinkUpsell)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useDeviceType = RobloxAppHooks.useDeviceType
local useRoactService = RobloxAppHooks.useRoactService
local AppLinking = require(parent.RoactServiceTags).AppLinking
local RobloxAppEnums = require(parent.RobloxAppEnums)
local DeviceType = RobloxAppEnums.DeviceType
local GetFFlagEnableDirectLinkForTablets = require(AmpUpsell.Flags.GetFFlagEnableDirectLinkForTablets)

local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking

local GetFFlagEnableRoactNetworkingForChallengeInteception = require(AmpUpsell.Flags.GetFFlagEnableRoactNetworkingForChallengeInteception)

local GetFFlagEnableNativePersonaInquiryForAmpIDVUpsell = require(AmpUpsell.Flags.GetFFlagEnableNativePersonaInquiryForAmpIDVUpsell)
local GetFFlagEnableAmpIDVUpsellAnalytics = require(AmpUpsell.Flags.GetFFlagEnableAmpIDVUpsellAnalytics)

local FacialAgeEstimationServiceWrapper = require(script.Parent.Parent.FacialAgeEstimation.FacialAgeEstimationServiceWrapper)

local AuthAnalytics = require(parent.AuthAnalytics)
local authMsgShown = AuthAnalytics.Events.authMsgShown
local authModalShown = AuthAnalytics.Events.authModalShown
local authFormInteraction = AuthAnalytics.Events.authFormInteraction

local fIntIDVPollDelay = GetFIntIDVPollDelay()
local fIntIDVMaxRetries = GetFIntIDVMaxRetries()

local function isFailure(sessionStatus): boolean -- 1 equivalent call inferred from this helper
	return sessionStatus == idvSessionStatusEnum.Failure
		or sessionStatus == idvSessionStatusEnum.RequiresManualReview
		or sessionStatus == idvSessionStatusEnum.RequiresRetry
		or sessionStatus == idvSessionStatusEnum.Expired
end

local function getErrorDescription(sessionStatus, localization) -- 1 equivalent call inferred from this helper
	if sessionStatus == idvSessionStatusEnum.Failure or sessionStatus == idvSessionStatusEnum.RequiresManualReview then
		return localization.declined
	elseif sessionStatus == idvSessionStatusEnum.RequiresRetry then
		return localization.retry
	elseif sessionStatus == idvSessionStatusEnum.Expired then
		return localization.timeout
	end
	return localization.retry
end

local function IDVUpsellContainer(props)
	local featureName = props.featureName
	local onSuccess = props.onSuccess
	local onFailure = props.onFailure
	local onCancelled = props.onCancelled
	local provider = if props.idvApiProvider then props.idvApiProvider else IDVApiProvider
	local deviceType = props.deviceType or useDeviceType()
	local navigation = useNavigation()
	local localization = useLocalization(idvErrorScreenStrings)
	local localization2 = useLocalization(idvWithQRCodeUpsellStrings)

	local entryPointEventCtx = props.entryPointEventCtx or ""
	local sessionId = props.metadata and props.metadata.sessionId or ""

	local state, setState = React.useState(nil)
	local ref = React.useRef(true)
	local state2, setState2 = React.useState(ActionStatusEnum.Unknown)
	local state3, setState3 = React.useState(false)
	local errorDescription, setErrorDescription = React.useState(localization.retry)
	local latestStepCompleted, setLatestStepCompleted = React.useState(0)
	local available = GetFFlagEnableNativePersonaInquiryForAmpIDVUpsell()
		and FacialAgeEstimationServiceWrapper.isAvailable()
	local v = GetFFlagEnableDirectLinkForTablets() and deviceType == DeviceType.Tablet or deviceType == DeviceType.Phone
	local roactService = useRoactService(AppLinking)
	local roactService2 = useRoactService(RoactNetworking)
	local schedulePoll = props.schedulePoll or function(callback, p: number)
		spawn(function()
			wait(p)
			callback()
		end)
	end

	local openIdvLink = props.openIdvLink or function(p)
		roactService:openURL(p)
	end

	local function openPrivacyPolicyLink()
		navigation.navigate(AppScreens.GenericWebPage, {
			detail = GetFStringBiometricPrivacyPolicyLink(),
			extraProps = {
				title = localization2.privacyPageHeader,
				transitionAnimation = "SlideInFromBottom",
			},
		})
	end

	local function updateChecklist(sessionStatus)
		if sessionStatus == idvSessionStatusEnum.Stored then
			setLatestStepCompleted(IDVStep.UpdatedRobloxProfile)
		elseif sessionStatus == idvSessionStatusEnum.Success then
			setLatestStepCompleted(IDVStep.Verified)
		elseif sessionStatus == idvSessionStatusEnum.Submitted then
			setLatestStepCompleted(IDVStep.GotResults)
		elseif sessionStatus == idvSessionStatusEnum.Started then
			setLatestStepCompleted(IDVStep.ConnectedMobile)
		end
	end

	local function reportErrorShown(p: string) -- 3 equivalent calls inferred from this helper
		if GetFFlagEnableAmpIDVUpsellAnalytics() then
			authModalShown(entryPointEventCtx, p, "idvFailed")
		end
	end

	local function pollIDVStatus(sessionIdentifier: string, fIntIDVMaxRetries: number, p: string)
		if fIntIDVMaxRetries == 0 then
			setState3(true)
			setErrorDescription(localization.timeout)
			reportErrorShown(p) -- inferred equivalent call
		else
			provider.getVerifiedStatus(sessionIdentifier)
				:andThen(function(p2)
					local isVerified = p2.isVerified
					local sessionStatus = p2.sessionStatus
					updateChecklist(sessionStatus)
					if isVerified and sessionStatus == idvSessionStatusEnum.Stored then
						if GetFFlagEnableAmpIDVUpsellAnalytics() then
							authMsgShown(entryPointEventCtx, p, "idvSuccess")
						end
						setState2(ActionStatusEnum.Success)
					elseif isFailure(sessionStatus) then -- inferred equivalent call
						setState3(true)
						setState2(ActionStatusEnum.Failure)
						setErrorDescription(getErrorDescription(sessionStatus, localization)) -- inferred equivalent call
						reportErrorShown(p) -- inferred equivalent call
					else
						schedulePoll(function()
							if ref.current then
								pollIDVStatus(sessionIdentifier, fIntIDVMaxRetries - 1, p)
							end
						end, fIntIDVPollDelay)
					end
				end)
				:catch(function(_)
					setState3(true)
					setErrorDescription(localization.retry)
					reportErrorShown(p) -- inferred equivalent call
				end)
		end
	end

	React.useEffect(function()
		ref.current = true
		local available = GetFFlagEnableNativePersonaInquiryForAmpIDVUpsell()
			and FacialAgeEstimationServiceWrapper.isAvailable()
		local fFlagEnableAmpIDVUpsellAnalytics = GetFFlagEnableAmpIDVUpsellAnalytics()
		local currentSessionId = sessionId

		local function afterStartVerification(data)
			local sessionIdentifier = data.sessionIdentifier
			if fFlagEnableAmpIDVUpsellAnalytics then
				currentSessionId = `{sessionId}_{sessionIdentifier}`
			end

			if available then
				if fFlagEnableAmpIDVUpsellAnalytics then
					authModalShown(entryPointEventCtx, currentSessionId, "nativeIDV")
				end
				return FacialAgeEstimationServiceWrapper.startFlow(sessionIdentifier, data.sessionToken)
					:andThen(function()
						pollIDVStatus(sessionIdentifier, fIntIDVMaxRetries, currentSessionId)
					end)
			end
			if fFlagEnableAmpIDVUpsellAnalytics then
				local text = v and "idvDirectLink" or "idvQRCode"
				authModalShown(entryPointEventCtx, currentSessionId, text)
			end
			pollIDVStatus(sessionIdentifier, fIntIDVMaxRetries, currentSessionId)
			setState(data.verificationLink)
			return Promise.resolve()
		end

		local v2
		if GetFFlagEnableRoactNetworkingForChallengeInteception() then
			v2 = provider.startVerificationWithWrappedNetworking(roactService2)
		else
			v2 = provider.startVerification()
		end

		v2:andThen(afterStartVerification):catch(function(err)
			if available and err and err.resultType == Enum.FacialAgeEstimationResultType.Cancel then
				if fFlagEnableAmpIDVUpsellAnalytics then
					authFormInteraction(entryPointEventCtx, currentSessionId, "idvCancelled")
				end
				setState2(ActionStatusEnum.Cancelled)
			else
				setState3(true)
				setErrorDescription(localization.retry)
				if fFlagEnableAmpIDVUpsellAnalytics then
					authModalShown(entryPointEventCtx, currentSessionId, "idvFailed")
				end
			end
		end)

		return function()
			ref.current = false
		end
	end, {})

	React.useEffect(function()
		if state2 == ActionStatusEnum.Success then
			onSuccess()
		elseif state2 == ActionStatusEnum.Cancelled then
			onCancelled()
		end
	end, { state2 })

	if state3 then
		return React.createElement(IDVErrorScreen, {
			errorTitle = localization.title,
			errorDescription = errorDescription,
			buttonText = localization.close,
			onClose = function()
				onFailure()
			end,
		})
	end
	if available and state2 == ActionStatusEnum.Cancelled then
		return nil
	elseif available and not state3 and (state2 == ActionStatusEnum.Unknown or state2 == ActionStatusEnum.Success) then
		return React.createElement(Loading, {
			size = IconSize.Large,
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		})
	end
	if v then
		return React.createElement(IDVDirectLinkUpsell, {
			featureName = featureName,
			idvLink = state,
			openIdvLink = openIdvLink,
			onClose = function()
				if GetFFlagEnableAmpIDVUpsellAnalytics() then
					authFormInteraction(entryPointEventCtx, sessionId, "idvCancelled")
				end
				setState2(ActionStatusEnum.Cancelled)
			end,
			openPrivacyPolicyLink = openPrivacyPolicyLink,
			latestStepCompleted = latestStepCompleted,
		})
	end
	return React.createElement(IDVWithQRCodeUpsell, {
		qrCodeLink = state,
		featureName = featureName,
		openPrivacyPolicyLink = openPrivacyPolicyLink,
		latestStepCompleted = latestStepCompleted,
		onClose = function()
			if GetFFlagEnableAmpIDVUpsellAnalytics() then
				authFormInteraction(entryPointEventCtx, sessionId, "idvCancelled")
			end
			setState2(ActionStatusEnum.Cancelled)
		end,
	})
end

return IDVUpsellContainer