local AmpUpsell = script:FindFirstAncestor("AmpUpsell")
local parent = AmpUpsell.Parent
local React = require(parent.React)
local VPCApiProvider = require(AmpUpsell.Common.VPCApiProvider)
local AmpApiProvider = require(AmpUpsell.Common.AmpApiProvider)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local vpcConfirmationScreenStrings = require(AmpUpsell.Common.LocalizationStrings).vpcConfirmationScreenStrings
local vpcUpsellGatherEmailStrings = require(AmpUpsell.Common.LocalizationStrings).vpcUpsellGatherEmailStrings
local VPCErrorScreen = require(script.Parent.VPCErrorScreen)
local VPCConfirmationScreen = require(script.Parent.VPCConfirmationScreen)
local VPCNewParentUpsell = require(script.Parent.VPCNewParentUpsell)
local isStringEmail = require(parent.AuthCommon).Utils.isStringEmail
local AppScreens = require(AmpUpsell.Common.AppScreens)
local GetFStringPrivacyPolicyLink = require(AmpUpsell.Flags.GetFStringPrivacyPolicyLink)
local useNavigation = require(parent.Navigation).useNavigation
local Enums = require(AmpUpsell.Common.Enums)
local ActionTypeEnum = Enums.ActionTypeEnum
local VPCStepEnum = Enums.VPCStepEnum
local VPCRetryBehaviorEnum = Enums.VPCRetryBehaviorEnum

local getRetryBehaviorFromErrorCodeAndRetryNum = require(AmpUpsell.Common.VPCErrorUtils).getRetryBehaviorFromErrorCodeAndRetryNum
local AccessResponseEnum = Enums.AccessResponseEnum
local AuthAnalytics = require(parent.AuthAnalytics)
local authMsgShown = AuthAnalytics.Events.authMsgShown
local authButtonClick = AuthAnalytics.Events.authButtonClick
local authFormInteraction = AuthAnalytics.Events.authFormInteraction
local vpcEventConstants = require(AmpUpsell.Common.EventConstants).vpcEventConstants
local useAppPolicy = require(parent.UniversalAppPolicy).useAppPolicy
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local ArgCheck = require(parent.ArgCheck)
local AppLinking = require(parent.RoactServiceTags).AppLinking

local GetFFlagEnableExternalBrowserForVPCPrivacyPolicy = require(AmpUpsell.Flags.GetFFlagEnableExternalBrowserForVPCPrivacyPolicy)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local FFlagLuaAppOdpRequestSentToast = require(parent.SharedFlags).FFlagLuaAppOdpRequestSentToast

local function VPCUpsellContainer(props)
	local onCancel = props.onCancel
	local onSuccess = props.onSuccess
	local provider = if props.vpcApiProvider then props.vpcApiProvider else VPCApiProvider
	local ampApiProvider = if props.ampApiProvider then props.ampApiProvider else AmpApiProvider
	local recourseAction = props.recourseAction
	local recourseData = props.recourseData
	local entryPointEventCtx = if props.entryPointEventCtx then props.entryPointEventCtx else ""
	local parentConsentTypes = props.parentConsentTypes
	local disablePortal = if props.disablePortal then props.disablePortal else false
	local isInExperienceEntry = if props.isInExperienceEntry then props.isInExperienceEntry else false
	local onRequestSent = props.onRequestSent
	local analyticsSessionId = props.analyticsSessionId
	local vpcEntryAnalytics = props.vpcEntryAnalytics

	local roactService = useRoactService(RoactNetworking)

	local appPolicy = false
	local roactService2
	if GetFFlagEnableExternalBrowserForVPCPrivacyPolicy() then
		appPolicy = useAppPolicy(function(p)
			return p.shouldUseExternalBrowserForDisclaimerLinks()
		end)
		roactService2 = useRoactService(AppLinking)
	end

	local current, setCurrent = React.useState(
		if recourseAction == ActionTypeEnum.ParentLink then VPCStepEnum.NewParentLoading else VPCStepEnum.AlreadyLinkedSendRequest
	)
	local errorCode, setErrorCode = React.useState("Unknown")
	local parentEmails, setParentEmails = React.useState({})
	local isChildSubjectToParentalControls, setIsChildSubjectToParentalControls = React.useState(true)

	local localization = useLocalization(vpcUpsellGatherEmailStrings)
	local canSendRequest, setCanSendRequest = React.useState(false)
	local textInput, setTextInput = React.useState("")
	local errorText, setErrorText = React.useState("")
	local navigation = useNavigation()

	local function openExternalBrowser(roactService, fStringPrivacyPolicyLink) -- 1 equivalent call inferred from this helper
		ArgCheck.isNotNil(roactService, "linking")
		ArgCheck.isType(fStringPrivacyPolicyLink, "string", "url")

		roactService:openURL(fStringPrivacyPolicyLink)
	end

	local function openPrivacyPolicyLink()
		if GetFFlagEnableExternalBrowserForVPCPrivacyPolicy() and appPolicy then
			openExternalBrowser(roactService2, GetFStringPrivacyPolicyLink()) -- inferred equivalent call
			return
		end
		navigation.navigate(AppScreens.GenericWebPage, {
			detail = GetFStringPrivacyPolicyLink(),
			extraProps = {
				title = localization.privacyLinkText,
				transitionAnimation = "SlideInFromBottom",
			},
		})
	end

	local function handleEmailInput(input: string) -- 1 equivalent call inferred from this helper
		setTextInput(input)
		if isStringEmail(input) then
			setCanSendRequest(true)
			setErrorText("")
		else
			setCanSendRequest(false)
			if input == "" then
				setErrorText("")
			else
				setErrorText(localization.errorText)
			end
		end
	end

	local retryNum, setRetryNum = React.useState(0)
	local onRetryAmp = props.onRetryAmp
	local function onRetryVPC()
		setRetryNum(retryNum + 1)
		setParentEmails({})
		setErrorCode("Unknown")
		handleEmailInput("") -- inferred equivalent call
		setCurrent(
			if recourseAction == ActionTypeEnum.ParentLink then VPCStepEnum.NewParentCollectEmail else VPCStepEnum.AlreadyLinkedSendRequest
		)
	end

	local function finishSuccessfulRequest(p)
		setCurrent(VPCStepEnum.RequestSent)
		if FFlagLuaAppOdpRequestSentToast and onRequestSent then
			pcall(onRequestSent, if p then p.sessionId else nil)
		end
	end

	local function getLinkedParentEmailsAndSendRequestToAllParents()
		provider.getLinkedParentEmails(roactService)
			:andThen(function(p)
				setParentEmails(p.parentEmails)
			end)
			:catch(function(_) end)

		provider.sendRequestToAllParents(roactService, parentConsentTypes, recourseData, analyticsSessionId)
			:andThen(finishSuccessfulRequest)
			:catch(function(err)
				setErrorCode(err.code)
				setCurrent(VPCStepEnum.Error)
			end)
	end

	local function sendRequestToNewParent(instance)
		provider.sendRequestToNewParent(roactService, instance, parentConsentTypes, recourseData, analyticsSessionId)
			:andThen(finishSuccessfulRequest)
			:catch(function(err)
				setErrorCode(err.code)
				setCurrent(VPCStepEnum.Error)
			end)
	end

	local function getIsChildSubjectToParentalControls()
		local featureAccess = ampApiProvider.getFeatureAccess({ "IsChildSubjectToParentalControls" })
		local flag = true
		if featureAccess.featureAccessList and featureAccess.featureAccessList[1] then
			flag = featureAccess.featureAccessList[1].access ~= AccessResponseEnum.Denied
		end
		setIsChildSubjectToParentalControls(flag)
		setCurrent(VPCStepEnum.NewParentCollectEmail)
	end

	React.useEffect(function()
		if recourseAction == ActionTypeEnum.ParentConsent then
			getLinkedParentEmailsAndSendRequestToAllParents()
		elseif recourseAction == ActionTypeEnum.ParentLink then
			getIsChildSubjectToParentalControls()
		end
	end, { retryNum })

	local ref = React.useRef(nil)
	local ref2 = React.useRef(false)
	React.useEffect(function()
		if vpcEntryAnalytics == nil or ref.current == current then
			return
		end
		ref.current = current
		if current == VPCStepEnum.NewParentCollectEmail then
			ref2.current = false
			vpcEntryAnalytics.remoteEmailShown()
		elseif current == VPCStepEnum.RequestSent then
			vpcEntryAnalytics.remoteRequestSent()
		elseif current == VPCStepEnum.Error then
			if getRetryBehaviorFromErrorCodeAndRetryNum(errorCode, retryNum) == VPCRetryBehaviorEnum.Success then
				vpcEntryAnalytics.remoteRequestSent()
			else
				vpcEntryAnalytics.remoteRequestError(errorCode)
			end
		end
	end, { current, errorCode, retryNum, vpcEntryAnalytics })

	if current == VPCStepEnum.RequestSent then
		authMsgShown(entryPointEventCtx, "", vpcEventConstants.confirmationPageLoadField, "")
		return React.createElement(VPCConfirmationScreen, {
			messageStrings = vpcConfirmationScreenStrings,
			parentEmails = parentEmails,
			onAck = function()
				authButtonClick(entryPointEventCtx, vpcEventConstants.confirmationPageButton)
				if vpcEntryAnalytics then
					vpcEntryAnalytics.remoteRequestOk()
				end
				onSuccess()
			end,
			onClose = if vpcEntryAnalytics
				then function()
					vpcEntryAnalytics.remoteRequestClose()
					authButtonClick(entryPointEventCtx, vpcEventConstants.confirmationPageButton)
					onSuccess()
				end
				else nil,

			disablePortal = disablePortal,
			isInExperienceEntry = isInExperienceEntry,
		})
	elseif current == VPCStepEnum.NewParentCollectEmail then
		authMsgShown(entryPointEventCtx, "", vpcEventConstants.collectEmailPageLoadField, "")
		return React.createElement(VPCNewParentUpsell, {
			onCancel = function()
				if vpcEntryAnalytics then
					vpcEntryAnalytics.remoteRequestClose()
				end
				onCancel()
			end,
			onCollectEmailAndSendRequest = function(p)
				authButtonClick(entryPointEventCtx, vpcEventConstants.collectEmailPageSubmitButton)
				if vpcEntryAnalytics then
					vpcEntryAnalytics.remoteEmailSubmit()
				end
				setParentEmails({ p })
				setCurrent(VPCStepEnum.NewParentSendRequest)
				sendRequestToNewParent(p)
			end,
			onTextChange = function(kind: string)
				authFormInteraction(entryPointEventCtx, vpcEventConstants.collectEmailPageInteractFormField)
				if vpcEntryAnalytics and not ref2.current and kind ~= "" then
					ref2.current = true
					vpcEntryAnalytics.remoteEmailEntered()
				end
				handleEmailInput(kind)
			end,
			canSendRequest = canSendRequest,
			textInput = textInput,
			openPrivacyPolicyLink = openPrivacyPolicyLink,
			errorText = errorText,
			messageStrings = vpcUpsellGatherEmailStrings,
			isChildSubjectToParentalControls = isChildSubjectToParentalControls,
			disablePortal = disablePortal,
			isInExperienceEntry = isInExperienceEntry,
		})
	elseif current == VPCStepEnum.AlreadyLinkedSendRequest then
		return nil
	elseif current == VPCStepEnum.NewParentSendRequest then
		return nil
	elseif current == VPCStepEnum.NewParentLoading then
		return nil
	end
	authMsgShown(entryPointEventCtx, "", vpcEventConstants.errorPageLoadField, errorCode)
	return React.createElement(VPCErrorScreen, {
		errorCode = errorCode,
		onRetryAmp = function()
			authButtonClick(entryPointEventCtx, vpcEventConstants.errorPageRetryButton)
			if vpcEntryAnalytics then
				vpcEntryAnalytics.remoteRequestRetry()
			end
			onRetryAmp()
		end,
		onRetryVPC = function()
			authButtonClick(entryPointEventCtx, vpcEventConstants.errorPageRetryButton)
			if vpcEntryAnalytics then
				vpcEntryAnalytics.remoteRequestRetry()
			end
			onRetryVPC()
		end,
		onCancel = function()
			authButtonClick(entryPointEventCtx, vpcEventConstants.errorPageCancelButton)
			if vpcEntryAnalytics then
				vpcEntryAnalytics.remoteRequestCancel()
			end
			onCancel()
		end,
		onClose = if vpcEntryAnalytics
			then function()
				vpcEntryAnalytics.remoteRequestClose()
				authButtonClick(entryPointEventCtx, vpcEventConstants.errorPageCancelButton)
				onCancel()
			end
			else nil,

		onSuccess = function()
			authButtonClick(entryPointEventCtx, vpcEventConstants.confirmationPageButton)
			if vpcEntryAnalytics then
				vpcEntryAnalytics.remoteRequestOk()
			end
			onSuccess()
		end,
		retryNum = retryNum,
		disablePortal = disablePortal,
		isInExperienceEntry = isInExperienceEntry,
	})
end

return VPCUpsellContainer