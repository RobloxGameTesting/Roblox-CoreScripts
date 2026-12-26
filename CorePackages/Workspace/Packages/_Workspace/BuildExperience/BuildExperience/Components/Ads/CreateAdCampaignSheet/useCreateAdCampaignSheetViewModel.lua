local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")

local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local DataHydration = require(parent.DataHydration)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local NumberLocalization = require(parent.Localization).NumberLocalization
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useOpenWebView = require(parent.WebViewUtils).useOpenWebView

local FFlagEnablePaidAds = require(BuildExperience.Flags.FFlagEnablePaidAds)
local FFlagBuildAdsManagerUniverseUrl = require(BuildExperience.Flags.FFlagBuildAdsManagerUniverseUrl)
local FFlagBuildAdsFundedNotCreatedError = require(parent.SharedFlags).FFlagBuildAdsFundedNotCreatedError
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local getAdsManagerUrl = require(script.Parent.Parent.getAdsManagerUrl)
local adCampaignEligibilityUtils = require(script.Parent.Parent.adCampaignEligibilityUtils)
local adCampaignScheduleUtils = require(script.Parent.Parent.adCampaignScheduleUtils)
local CreateAdCampaignSheetConfig = require(script.Parent.CreateAdCampaignSheetConfig)
local CreateAdCampaignSheetView = require(script.Parent.CreateAdCampaignSheetView)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local useOpenBuyRobuxWebView = require(BuildExperience.Components.CreatorCreditSheet.useOpenBuyRobuxWebView)
local useOpenWebViewWithResumeRefresh = require(BuildExperience.utils.useOpenWebViewWithResumeRefresh)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local DataStatus = DataHydration.DataStatus
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local IconName = Foundation.Enums.IconName
local campaignEndMs = adCampaignScheduleUtils.campaignEndMs
local useDefaultFocusBehavior = ReactFocusNavigation.useDefaultFocusBehavior
local useFocusRoot = FocusNavigationUtils.useFocusRoot

local _ = {
	Pending = "pending",
	Succeeded = "succeeded",
	Failed = "failed",
}

local signal = Signals.createSignal({ status = "succeeded" })

local v = {
	isDismissed = false,
	isRetryPending = false,
	isSheetHiddenAfterRetry = false,
	markRetrying = function() end,
	markDismissed = function() end,
}

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local function formatNumber(value: number) -- 4 equivalent calls inferred from this helper
	return NumberLocalization.localize(string.format("%.0f", math.floor(value)), LocalizationService.RobloxLocaleId)
end

local function requireCampaignValue(runStartTimeMs: number?, p: string): number? -- 1 equivalent call inferred from this helper
	if runStartTimeMs == nil then
		error(`{p} is required for the two-option ad campaign sheet`)
	end
	return runStartTimeMs
end

local function requireCampaignOffers(campaignOffers) -- 1 equivalent call inferred from this helper
	if campaignOffers == nil or campaignOffers.feedback == nil and campaignOffers.plays == nil then
		error("campaignOffers is required for the two-option ad campaign sheet")
	end
	return campaignOffers
end

local function getCampaignOffer(campaignOffers, kind: string?) -- 2 equivalent calls inferred from this helper
	if kind == "feedback" then
		return campaignOffers.feedback
	end
	return if kind == "plays" then campaignOffers.plays else nil
end

local function toCampaignOption(data, title: string, runDates: string, description: string, free: string)
	local isFree = data.fundingType == "free"
	return {
		value = data.campaignOption,
		title = title,
		runDates = runDates,
		description = description,
		priceText = if isFree then free else formatNumber(data.priceRobux), -- inferred equivalent call
		originalPriceText = if isFree then formatNumber(data.priceRobux) else nil, -- inferred equivalent call
	}
end

local function useTwoOptionsControls(
	isOpen: boolean,
	onClose,
	onCreate,
	campaignOffers,
	isCreatePending: boolean,
	hasCreateError: boolean,
	callback,
	attemptedOption,
	adsManager: string,
	universeId: number?,
	flag: boolean,
	isRetryPending: boolean,
	isSheetHiddenAfterRetry: boolean,
	flag2: boolean,
	universeId2: number?
)
	local preferredInput = Responsive.usePreferredInput()
	local adCampaignCheckFunds = CreatorAgentChat.getCreatorAgentChatStore(false).adCampaignCheckFunds
	local defaultOffer = adCampaignEligibilityUtils.getDefaultOffer(campaignOffers)
	local campaignOption =
		if attemptedOption ~= nil then attemptedOption.campaignOption else defaultOffer.campaignOption
	local state, setState = React.useState(campaignOption)
	local ref = React.useRef(nil)

	local state2, setState2 = React.useState(nil)

	local signalState = SignalsReact.useSignalState(if state2 ~= nil then state2.state else signal)
	local callback2 = React.useCallback(function(p)
		if p == nil or p.fundingType ~= "paid" then
			setState2(nil)
			return
		end
		setState2(adCampaignCheckFunds({ campaignOption = p.campaignOption }))
	end, { adCampaignCheckFunds })
	React.useEffect(function()
		if state2 == nil then
			return
		end
		return function()
			state2.dispose()
		end
	end, { state2 or false })

	React.useEffect(function()
		if not isOpen then
			if not hasCreateError then
				setState(campaignOption)
			end
			setState2(nil)
			return
		end
		setState(function(p)
			if (isCreatePending or hasCreateError) and getCampaignOffer(campaignOffers, p) ~= nil then -- inferred equivalent call
				return p
			end
			return campaignOption
		end)
	end, { isOpen, isCreatePending, hasCreateError, campaignOption, campaignOffers })
	local campaignOffer = getCampaignOffer(campaignOffers, state) -- inferred equivalent call

	local isErrorForSelectedOption = hasCreateError and (ref.current == nil or ref.current == state)
	React.useEffect(function()
		if isOpen and not isErrorForSelectedOption and not isCreatePending then
			callback2(campaignOffer)
		end
	end, { isOpen, isCreatePending, isErrorForSelectedOption, campaignOffer, callback2 })

	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onClose()
					object:cancel()
				end),
			},
		}
	end, { onClose })

	local isFundedErrorDialogOpen = FFlagBuildAdsFundedNotCreatedError
		and isOpen
		and (flag and isErrorForSelectedOption or isRetryPending)
	local isSheetHidden = FFlagBuildAdsFundedNotCreatedError and (isFundedErrorDialogOpen or isSheetHiddenAfterRetry)
	local focusRoot = useFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,

		isFocusable = isOpen and not isSheetHidden,
		shouldRestoreFocus = false,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})
	local defaultOptionRef, sheetRootRef = useDefaultFocusBehavior(focusRoot)
	local onOptionChanged = React.useCallback(function(p: string)
		if FFlagBuildAdsFundedNotCreatedError and flag2 then
			return
		end
		setState(p)
	end, { flag2 })
	local result = signalState.result
	local isPaid = campaignOffer ~= nil and campaignOffer.fundingType == "paid"
	local isFundingCheckPending = not isCreatePending
		and not isErrorForSelectedOption
		and isPaid
		and (state2 == nil or signalState.status == "pending")
	local isFailed = not isCreatePending and not isErrorForSelectedOption and isPaid and signalState.status == "failed"

	local canFund = isPaid and signalState.status == "succeeded" and result ~= nil and result.canFund
	local shouldBuyRobux = not isCreatePending
		and not isErrorForSelectedOption
		and isPaid
		and signalState.status == "succeeded"
		and result ~= nil
		and not result.canFund
	local callback3 = React.useCallback(function()
		callback()
		if isOpen and isPaid then
			callback2(campaignOffer)
		end
	end, { isOpen, isPaid, campaignOffer, callback2, callback })
	local openBuyRobuxWebView = useOpenBuyRobuxWebView(callback3)

	local openWebViewWithResumeRefresh = if FFlagBuildAdsManagerUniverseUrl
		then useOpenWebViewWithResumeRefresh(getAdsManagerUrl.getAdsManagerUrl(universeId), adsManager, callback3)
		else useOpenWebViewWithResumeRefresh(
			getAdsManagerUrl.getDefaultAdsManagerUrl(),
			adsManager,
			callback3
		)

	local fn = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useCallback(
			function(p, context: string, buyRobuxAttemptId: string?)
				local state3 = {
					context = context,
					isInExperience = game.GameId == 0 and "false" or "true",
				}
				if state ~= nil then
					state3.campaignOption = state
				end
				if buyRobuxAttemptId ~= nil then
					state3.buyRobuxAttemptId = buyRobuxAttemptId
				end
				sendBuildExperienceEvent(p, { universeId = universeId2 }, state3)
			end,
			{ state, universeId2 }
		)
		else nil

	local fn2 = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useCallback(function(context: string)
			local id = HttpService:GenerateGUID(false)
			if fn ~= nil then
				fn("BUY_ROBUX_CLICK", context, id)
			end
			openBuyRobuxWebView({ id = id, context = context, granularity = { universeId = universeId2 } })
		end, { fn, openBuyRobuxWebView, universeId2 })
		else nil

	local v = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useCallback(function()
			if fn2 ~= nil then
				fn2("ad_campaign_balance")
			end
		end, { fn2 })
		else nil

	local v2 = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useCallback(function()
			if fn ~= nil then
				fn("ADS_MANAGER_OPEN_CLICK", "ad_credits_callout")
			end
			openWebViewWithResumeRefresh()
		end, { fn, openWebViewWithResumeRefresh })
		else nil

	local onCreate2 = React.useCallback(
		function()
			if shouldBuyRobux then
				if FFlagBuildExperienceAdsAndRobuxTelemetry and fn2 ~= nil then
					fn2("ad_campaign_primary")
				else
					openBuyRobuxWebView()
				end
				return
			end
			if isFailed then
				callback2(campaignOffer)
				return
			end
			if isPaid and not isErrorForSelectedOption and not canFund then
				return
			end
			if campaignOffer == nil then
				return
			end
			ref.current = campaignOffer.campaignOption
			onCreate({
				paymentType = campaignOffer.fundingType,
				campaignOption = campaignOffer.campaignOption,
			})
		end,
		{
			onCreate,
			campaignOffer,
			shouldBuyRobux,
			openBuyRobuxWebView,
			isPaid,
			isErrorForSelectedOption,
			canFund,
			isFailed,
			callback2,
			if FFlagBuildExperienceAdsAndRobuxTelemetry then fn2 else nil,
		}
	)

	return {
		sheetRootRef = sheetRootRef,
		defaultOptionRef = defaultOptionRef,
		selectedOption = state,
		showCloseButton = preferredInput ~= Responsive.Input.Directional,
		isFundingCheckPending = isFundingCheckPending,
		isPrimaryActionDisabled = campaignOffer == nil
			or not isErrorForSelectedOption and isPaid and not canFund and not shouldBuyRobux and not isFailed,

		shouldBuyRobux = shouldBuyRobux,
		showAdCreditsCallout = not isCreatePending and canFund and result.fundingSource == "ad_credit",
		isErrorForSelectedOption = isErrorForSelectedOption,
		isFundedErrorDialogOpen = isFundedErrorDialogOpen,
		isSheetHidden = isSheetHidden,
		onOptionChanged = onOptionChanged,
		onOpenBuyRobux = if FFlagBuildExperienceAdsAndRobuxTelemetry and v ~= nil then v else openBuyRobuxWebView,

		onOpenAdsManager =
			if FFlagBuildExperienceAdsAndRobuxTelemetry and v2 ~= nil then v2 else openWebViewWithResumeRefresh,

		onCreate = onCreate2,
	}
end

local function useFundedErrorDialogFlow(wasOpen: boolean, wasCreatePending: boolean, hasCreateError: boolean)
	local state, setState = React.useState({
		wasCreatePending = wasCreatePending,
		wasOpen = wasOpen,
		isDismissed = false,
		isRetrying = false,
		isHiddenAfterRetry = false,
	})
	local currentState = state

	if state.wasCreatePending ~= wasCreatePending or state.wasOpen ~= wasOpen then
		local v = state.wasCreatePending and not wasCreatePending
		currentState = {
			wasCreatePending = wasCreatePending,
			wasOpen = wasOpen,
			isDismissed = state.isDismissed and not v,
			isRetrying = state.isRetrying and not v,
			isHiddenAfterRetry = wasOpen and (state.isHiddenAfterRetry or v and state.isRetrying and not hasCreateError),
		}
		setState(currentState)
	end
	return {
		isDismissed = currentState.isDismissed,
		isRetryPending = wasCreatePending and currentState.isRetrying,

		isSheetHiddenAfterRetry = currentState.isHiddenAfterRetry and not wasCreatePending and not hasCreateError,
		markRetrying = function()
			local clone = table.clone(currentState)
			clone.isRetrying = true
			setState(clone)
		end,
		markDismissed = function()
			local clone = table.clone(currentState)
			clone.isDismissed = true
			clone.isRetrying = false
			setState(clone)
		end,
	}
end

local function useCloseWhileSheetShown(current: boolean, onClose)
	local ref = React.useRef(current)

	ref.current = current
	return React.useCallback(function()
		if ref.current then
			return
		end
		onClose()
	end, { onClose })
end

local function useCreateAdCampaignSheetViewModel(data)
	local creatorCreditStore = CreatorCredit.getCreatorCreditStore(false)
	local quotaSummary = React.useMemo(function()
		return creatorCreditStore.getQuotaSummary()
	end, { creatorCreditStore })
	local signalState = SignalsReact.useSignalState(quotaSummary.data)
	local signalState2 = SignalsReact.useSignalState(quotaSummary.status)

	local openWebView = useOpenWebView()
	local campaignOffers

	if FFlagEnablePaidAds then
		campaignOffers = data.campaignOffers
		requireCampaignOffers(campaignOffers) -- inferred equivalent call
	else
		campaignOffers = nil
	end
	local feedback = if campaignOffers ~= nil then campaignOffers.feedback else nil
	local plays = if campaignOffers ~= nil then campaignOffers.plays else nil
	local durationDays
	if FFlagEnablePaidAds and feedback ~= nil then
		durationDays = feedback.durationDays
	else
		durationDays = data.campaignDurationDays or CreateAdCampaignSheetConfig.DEFAULT_CAMPAIGN_DURATION_DAYS
	end
	local priceRobux
	if FFlagEnablePaidAds and feedback ~= nil then
		priceRobux = feedback.priceRobux
	else
		priceRobux = data.estimatedPriceRobux or CreateAdCampaignSheetConfig.DEFAULT_ESTIMATED_PRICE_ROBUX
	end
	local runStartTimeMs

	if FFlagEnablePaidAds then
		runStartTimeMs = data.runStartTimeMs
		requireCampaignValue(runStartTimeMs, "runStartTimeMs") -- inferred equivalent call
	else
		runStartTimeMs = data.runStartTimeMs or CreateAdCampaignSheetConfig.DEFAULT_RUN_START_TIME_MS
	end
	local ms
	if FFlagEnablePaidAds then
		ms = campaignEndMs(runStartTimeMs, durationDays)
	elseif data.runEndTimeMs ~= nil then
		ms = data.runEndTimeMs
	else
		ms = CreateAdCampaignSheetConfig.DEFAULT_RUN_END_TIME_MS
	end
	local date
	if data.useLocalRunDates == true then
		date = LocalizationStrings.formatAdCampaignSheetLocalDate
	else
		date = LocalizationStrings.formatAdCampaignSheetDate
	end
	local startDate = date(runStartTimeMs)
	local endDate = date(ms)

	local adCampaignSheetTitle
	if FFlagEnablePaidAds then
		adCampaignSheetTitle = LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_TITLE
	else
		adCampaignSheetTitle = LocalizationStrings.AD_CAMPAIGN_SHEET_TITLE
	end

	local adCampaignSheetModerationNotice
	if FFlagEnablePaidAds then
		adCampaignSheetModerationNotice = LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_MODERATION_NOTICE
	else
		adCampaignSheetModerationNotice = LocalizationStrings.AD_CAMPAIGN_SHEET_MODERATION_NOTICE
	end
	local state = {
		title = adCampaignSheetTitle,
		description = {
			LocalizationStrings.AD_CAMPAIGN_SHEET_DESCRIPTION,
			durationDays = durationDays,
		},
		campaignTitle = {
			LocalizationStrings.AD_CAMPAIGN_SHEET_CAMPAIGN_TITLE,
			durationDays = durationDays,
		},
		runDates = {
			LocalizationStrings.AD_CAMPAIGN_SHEET_RUN_DATES,
			startDate = startDate,
			endDate = endDate,
		},
		free = LocalizationStrings.AD_CAMPAIGN_SHEET_FREE,
		earnedRobuxDisclaimer = LocalizationStrings.AD_CAMPAIGN_SHEET_EARNED_ROBUX_DISCLAIMER,
		includedTitle = LocalizationStrings.AD_CAMPAIGN_SHEET_INCLUDED_TITLE,
		maximizePlays = LocalizationStrings.AD_CAMPAIGN_SHEET_MAXIMIZE_PLAYS,
		targetPlayers = LocalizationStrings.AD_CAMPAIGN_SHEET_TARGET_PLAYERS,
		performanceReport = LocalizationStrings.AD_CAMPAIGN_SHEET_PERFORMANCE_REPORT,
		legal = {
			LocalizationStrings.AD_CAMPAIGN_SHEET_LEGAL,
			advertisingTermsStart = CreateAdCampaignSheetConfig.ADVERTISING_TERMS_START_MARKER,
			advertisingTermsEnd = CreateAdCampaignSheetConfig.ADVERTISING_TERMS_END_MARKER,
			advertisingStandardsStart = CreateAdCampaignSheetConfig.ADVERTISING_STANDARDS_START_MARKER,
			advertisingStandardsEnd = CreateAdCampaignSheetConfig.ADVERTISING_STANDARDS_END_MARKER,
		},
		create = LocalizationStrings.AD_CAMPAIGN_SHEET_CREATE,
		moderationNotice = adCampaignSheetModerationNotice,
		createError = LocalizationStrings.AD_CAMPAIGN_SHEET_CREATE_ERROR,
	}
	if FFlagEnablePaidAds then
		state.forbiddenError = LocalizationStrings.AD_CAMPAIGN_SHEET_FORBIDDEN_ERROR
		state.insufficientFundsError = LocalizationStrings.AD_CAMPAIGN_SHEET_INSUFFICIENT_FUNDS_ERROR
		state.internalError = LocalizationStrings.AD_CAMPAIGN_SHEET_INTERNAL_ERROR
		state.missingThumbnailError = LocalizationStrings.AD_CAMPAIGN_SHEET_MISSING_THUMBNAIL_ERROR
		state.introduction = LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_INTRODUCTION
		state.startCampaignTitle = LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_CAMPAIGN_PICKER_TITLE
		if feedback ~= nil then
			state.feedbackOptionTitle = {
				LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_OPTION_TITLE,
				durationDays = feedback.durationDays,
			}
			state.feedbackRunDates = {
				LocalizationStrings.AD_CAMPAIGN_SHEET_RUN_DATES,
				startDate = startDate,
				endDate = date(campaignEndMs(runStartTimeMs, feedback.durationDays)),
			}
			state.feedbackDescription = LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_SHORT_DESCRIPTION
		end
		if plays ~= nil then
			state.playsOptionTitle = {
				LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_OPTION_TITLE,
				durationDays = plays.durationDays,
			}
			state.playsRunDates = {
				LocalizationStrings.AD_CAMPAIGN_SHEET_RUN_DATES,
				startDate = startDate,
				endDate = date(campaignEndMs(runStartTimeMs, plays.durationDays)),
			}
			state.playsDescription = LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_LONG_DESCRIPTION
		end
		state.buyRobux = LocalizationStrings.CREATOR_CREDIT_BUY_ROBUX_BUTTON
		state.adCreditsTitle = LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_AD_CREDITS_TITLE
		state.adCreditsAction = LocalizationStrings.TWO_OPTIONS_AD_CAMPAIGN_SHEET_AD_CREDITS_ACTION
		state.adsManager = LocalizationStrings.ADS_STATS_ADS_MANAGER
		if FFlagBuildAdsFundedNotCreatedError then
			state.fundedNotCreatedTitle = LocalizationStrings.AD_CAMPAIGN_SHEET_FUNDED_NOT_CREATED_TITLE
			state.fundedNotCreatedDescription = LocalizationStrings.AD_CAMPAIGN_SHEET_FUNDED_NOT_CREATED_DESCRIPTION
			state.retry = LocalizationStrings.AD_CAMPAIGN_SHEET_RETRY
		end
	end
	local localization = useLocalization(state)

	local waitForCreateResult = data.waitForCreateResult == true
	local isCreatePending = waitForCreateResult and data.isCreatePending == true
	local hasCreateError = waitForCreateResult and data.hasCreateError == true

	local v2 = FFlagBuildAdsFundedNotCreatedError
		and FFlagEnablePaidAds
		and data.createErrorKind == "funded_not_created"
	local v3 = v
	if FFlagBuildAdsFundedNotCreatedError then
		v3 = useFundedErrorDialogFlow(data.isOpen, isCreatePending, hasCreateError)
	end
	local createErrorText = localization.createError
	if FFlagEnablePaidAds and hasCreateError then
		local createErrorKind = data.createErrorKind
		if createErrorKind == "payment_required" then
			createErrorText = localization.insufficientFundsError
		elseif createErrorKind == "ineligible" then
			createErrorText = localization.forbiddenError
		elseif createErrorKind == "missing_thumbnail" then
			createErrorText = localization.missingThumbnailError
		else
			createErrorText = localization.internalError
		end
	end
	if v2 then
		createErrorText = localization.fundedNotCreatedDescription
	end
	local v4 = v2 and not v3.isDismissed

	local v5 = v2 and hasCreateError

	local onClose = React.useCallback(function()
		if isCreatePending then
			return
		end
		data.onClose()
	end, { data.onClose, isCreatePending })

	local onCreate = React.useCallback(function(p)
		data.onCreate(p)
		if not waitForCreateResult then
			onClose()
		end
	end, { data.onCreate, onClose, waitForCreateResult })
	local onAdvertisingTerms = React.useCallback(function(p: string)
		openWebView(CreateAdCampaignSheetConfig.ADVERTISING_TERMS_URL, p)
	end, { openWebView })
	local onAdvertisingStandards = React.useCallback(function(p: string)
		openWebView(CreateAdCampaignSheetConfig.ADVERTISING_STANDARDS_URL, p)
	end, { openWebView })
	local twoOptionsControls
	if FFlagEnablePaidAds then
		local callback = React.useCallback(function()
			creatorCreditStore.refreshQuotaSummary():catch(function() end)
		end, { creatorCreditStore })

		twoOptionsControls = useTwoOptionsControls(
			data.isOpen,
			onClose,
			onCreate,
			campaignOffers,
			isCreatePending,
			hasCreateError,
			callback,
			data.attemptedOption,
			localization.adsManager,
			if FFlagBuildAdsManagerUniverseUrl then data.universeId else nil,
			v4,
			v3.isRetryPending,
			v3.isSheetHiddenAfterRetry,
			v5,
			if FFlagBuildExperienceAdsAndRobuxTelemetry then data.universeId else nil
		)
	end
	local onClose2 = onClose
	if FFlagBuildAdsFundedNotCreatedError then
		onClose2 = useCloseWhileSheetShown(twoOptionsControls ~= nil and twoOptionsControls.isSheetHidden, onClose)
	end

	local balanceState, balanceText

	if signalState ~= nil then
		balanceState = "ready"
		balanceText = formatNumber(signalState.robuxBalance) -- inferred equivalent call
	elseif signalState2 == DataStatus.Failed then
		balanceState = "failed"
		balanceText = CreateAdCampaignSheetConfig.BALANCE_UNAVAILABLE
	else
		balanceState = "loading"
		balanceText = CreateAdCampaignSheetConfig.BALANCE_LOADING
	end

	if FFlagEnablePaidAds then
		local twoOptionsControls2 = twoOptionsControls
		return {
			variant = "twoOptions",
			isOpen = data.isOpen and not twoOptionsControls2.isSheetHidden,
			sheetRootRef = twoOptionsControls2.sheetRootRef,
			title = localization.title,
			description = localization.introduction,
			startCampaignTitle = localization.startCampaignTitle,
			selectedOption = twoOptionsControls2.selectedOption,
			defaultOptionRef = twoOptionsControls2.defaultOptionRef,
			feedbackOption = if feedback ~= nil
				then toCampaignOption(
					feedback,
					localization.feedbackOptionTitle,
					localization.feedbackRunDates,
					localization.feedbackDescription,
					localization.free
				)
				else nil,

			playsOption = if plays ~= nil
				then toCampaignOption(
					plays,
					localization.playsOptionTitle,
					localization.playsRunDates,
					localization.playsDescription,
					localization.free
				)
				else nil,

			legalText = localization.legal,
			createText = if twoOptionsControls2.shouldBuyRobux then localization.buyRobux else localization.create,
			moderationNotice = localization.moderationNotice,
			isCreatePending = isCreatePending,
			isFundingCheckPending = twoOptionsControls2.isFundingCheckPending,
			isCreateDisabled = twoOptionsControls2.isPrimaryActionDisabled,
			showAdCreditsCallout = twoOptionsControls2.showAdCreditsCallout,
			adCreditsTitle = localization.adCreditsTitle,
			adCreditsAction = localization.adCreditsAction,
			hasCreateError = twoOptionsControls2.isErrorForSelectedOption and not v4,
			createErrorText = createErrorText,
			fundedErrorDialog = if twoOptionsControls2.isFundedErrorDialogOpen
				then {
					title = localization.fundedNotCreatedTitle,
					description = localization.fundedNotCreatedDescription,
					retryText = localization.retry,
					isRetryPending = isCreatePending,
					onRetry = function()
						v3.markRetrying()
						twoOptionsControls2.onCreate()
					end,
					onDismiss = function()
						if isCreatePending then
							return
						end
						v3.markDismissed()
						onClose()
					end,
				}
				else nil,

			isOptionLocked = if FFlagBuildAdsFundedNotCreatedError then v5 else nil,
			balanceState = balanceState,
			balanceText = balanceText,
			showCloseButton = twoOptionsControls2.showCloseButton,
			onOptionChanged = twoOptionsControls2.onOptionChanged,
			onOpenBuyRobux = twoOptionsControls2.onOpenBuyRobux,
			onOpenAdsManager = twoOptionsControls2.onOpenAdsManager,
			onClose = onClose2,
			onCreate = twoOptionsControls2.onCreate,
			onAdvertisingTerms = onAdvertisingTerms,
			onAdvertisingStandards = onAdvertisingStandards,
		}
	end

	return {
		variant = "freeOptionOnly",
		isOpen = data.isOpen,
		title = localization.title,
		description = localization.description,
		campaignTitle = localization.campaignTitle,
		estimatedPriceText = formatNumber(priceRobux), -- inferred equivalent call
		freeText = localization.free,
		earnedRobuxDisclaimer = localization.earnedRobuxDisclaimer,
		includedTitle = localization.includedTitle,
		benefits = {
			{
				icon = IconName.Calendar,
				text = localization.runDates,
			},
			{
				icon = IconName.CirclePlay,
				text = localization.maximizePlays,
			},
			{
				icon = IconName.ThreePeople,
				text = localization.targetPlayers,
			},
			{
				icon = IconName.ChartScatterPlot,
				text = localization.performanceReport,
			},
		},
		legalText = localization.legal,
		createText = localization.create,
		moderationNotice = localization.moderationNotice,
		balanceState = balanceState,
		balanceText = balanceText,
		isCreatePending = isCreatePending,
		hasCreateError = hasCreateError,
		createErrorText = createErrorText,
		onClose = onClose,
		onCreate = onCreate,
		onAdvertisingTerms = onAdvertisingTerms,
		onAdvertisingStandards = onAdvertisingStandards,
	}
end

return useCreateAdCampaignSheetViewModel