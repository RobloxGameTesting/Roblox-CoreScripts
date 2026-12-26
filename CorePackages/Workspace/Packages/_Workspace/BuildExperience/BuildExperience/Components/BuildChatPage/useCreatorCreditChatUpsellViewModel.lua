local LocalizationService = game:GetService("LocalizationService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization
local NumberLocalization = Localization.NumberLocalization

local CreatorCreditConfig = require(BuildExperience.CreatorCreditConfig)
local useOpenBuyRobuxWebView = require(BuildExperience.Components.CreatorCreditSheet.useOpenBuyRobuxWebView)

local useRefreshCreatorCreditOnUnhide = require(BuildExperience.Components.CreatorCreditSheet.useRefreshCreatorCreditOnUnhide)
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local creatorCreditCardTelemetry = require(script.Parent.creatorCreditCardTelemetry)
local GetBuildCreatorCreditRefreshStore = require(BuildExperience.Stores.GetBuildCreatorCreditRefreshStore)
local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore

local function formatRobux(requiredRobux: number) -- 1 equivalent call inferred from this helper
	return NumberLocalization.localize(
		string.format("%.0f", math.floor(requiredRobux)),
		LocalizationService.RobloxLocaleId
	)
end

local function getQuotaBlockReason(data)
	if data == nil then
		return nil
	end
	if FFlagBuildExperienceModelPicker then
		return if data.allowed == false then data.reason else nil
	end
	if data.allowed ~= nil then
		return if data.allowed then nil else data.reason
	end
	if data.freeTrialRemaining > 0 then
		return nil
	end
	if not data.limitSettings.additionalUsageEnabled then
		return "FreeTrialExhausted"
	end
	if data.robuxBalance < CreatorCreditConfig.FIntMinimumUsableRobuxBalance then
		return "InsufficientRobuxBalance"
	end

	if data.limitSettings.dailyLimitSet and data.limitRemaining < CreatorCreditConfig.FIntMinimumUsableRobuxBalance then
		return "DailyLimitReached"
	end
	return nil
end

local function useCreatorCreditChatUpsellViewModel(data)
	local creatorCreditStore = CreatorCredit.getCreatorCreditStore(false)
	local signalState
	if FFlagBuildExperienceModelPicker then
		signalState = SignalsReact.useSignalState(LocalUserIdStore.getCurrentUserId)
	end
	local result = React.useMemo(function()
		if FFlagBuildExperienceModelPicker then
			return assert(creatorCreditStore.getTierQuotaSummary, "Model picker requires tier quotas")(
				"PRODUCT_BUILD",
				data.namedTier or "default"
			)
		end
		return creatorCreditStore.getQuotaSummary()
	end, { creatorCreditStore, if FFlagBuildExperienceModelPicker then data.namedTier else nil, signalState })
	local signalState2 = SignalsReact.useSignalState(result.data)
	local nextResetEligibleTime = if signalState2 ~= nil then signalState2.nextResetEligibleTime else nil

	local requiredRobux
	if FFlagBuildExperienceModelPicker and signalState2 ~= nil and signalState2.blockDetails ~= nil then
		local requiredRobux2 = signalState2.blockDetails.requiredRobux
		if requiredRobux2 ~= nil and requiredRobux2 > 0 then
			requiredRobux = requiredRobux2
		end
	end

	local CREATOR_CREDIT_ADJUST_LIMIT_BUTTON = LocalizationStrings.CREATOR_CREDIT_ADJUST_LIMIT_BUTTON
	local CREATOR_CREDIT_BUY_MORE_ROBUX_DESCRIPTION = LocalizationStrings.CREATOR_CREDIT_BUY_MORE_ROBUX_DESCRIPTION
	local CREATOR_CREDIT_BUY_MORE_ROBUX_TITLE = LocalizationStrings.CREATOR_CREDIT_BUY_MORE_ROBUX_TITLE
	local CREATOR_CREDIT_BUY_ROBUX_SHEET_CONFIRM = LocalizationStrings.CREATOR_CREDIT_BUY_ROBUX_SHEET_CONFIRM
	local CREATOR_CREDIT_BUY_ROBUX_BUTTON
	if requiredRobux ~= nil then
		CREATOR_CREDIT_BUY_ROBUX_BUTTON = LocalizationStrings.CREATOR_CREDIT_BUY_ROBUX_BUTTON
	end
	local CREATOR_CREDIT_INSUFFICIENT_ROBUX_TITLE
	if requiredRobux ~= nil then
		CREATOR_CREDIT_INSUFFICIENT_ROBUX_TITLE = LocalizationStrings.CREATOR_CREDIT_INSUFFICIENT_ROBUX_TITLE
	end
	local insufficientDescription

	if requiredRobux ~= nil then
		insufficientDescription = {
			if data.namedTier == "advanced"
				then LocalizationStrings.CREATOR_CREDIT_INSUFFICIENT_ROBUX_ADVANCED_AMOUNT_DESCRIPTION
				else LocalizationStrings.CREATOR_CREDIT_INSUFFICIENT_ROBUX_DEFAULT_AMOUNT_DESCRIPTION,
			ROBUX = formatRobux(requiredRobux), -- inferred equivalent call
		}
	else
		insufficientDescription = nil
	end

	local v = {
		adjustLimit = CREATOR_CREDIT_ADJUST_LIMIT_BUTTON,
		buyMoreDescription = CREATOR_CREDIT_BUY_MORE_ROBUX_DESCRIPTION,
		buyMoreTitle = CREATOR_CREDIT_BUY_MORE_ROBUX_TITLE,
		buyRobux = CREATOR_CREDIT_BUY_ROBUX_SHEET_CONFIRM,
		modelBuyRobux = CREATOR_CREDIT_BUY_ROBUX_BUTTON,
		insufficientTitle = CREATOR_CREDIT_INSUFFICIENT_ROBUX_TITLE,
		insufficientDescription = insufficientDescription,
		dailyLimitDescription = LocalizationStrings.CREATOR_CREDIT_DAILY_LIMIT_REACHED_DESCRIPTION,
		dailyLimitTitle = LocalizationStrings.CREATOR_CREDIT_DAILY_LIMIT_REACHED_TITLE,
		freeTrialDescription = LocalizationStrings.CREATOR_CREDIT_FREE_LIMIT_REACHED_DESCRIPTION,
		freeTrialTitle = LocalizationStrings.CREATOR_CREDIT_FREE_LIMIT_REACHED_TITLE,
		freeTrialAction = LocalizationStrings.CREATOR_CREDIT_MANAGE_USAGE_BUTTON,
		notNow = LocalizationStrings.CREATOR_CREDIT_NOT_NOW_BUTTON,
		viewUsage = LocalizationStrings.CREATOR_CREDIT_VIEW_USAGE_BUTTON,
	}

	local localization = useLocalization(v)

	local state, setState = React.useState(false)
	local outOfCreditsPromptFailureCount = data.outOfCreditsPromptFailureCount or 0
	local ref = React.useRef(outOfCreditsPromptFailureCount)
	local ref2 = React.useRef(0)

	local state2, setState2 = React.useState(nil)
	local ref3 = if FFlagBuildExperienceModelPicker then React.useRef(signalState2) else nil
	local callback = React.useCallback(function()
		local current = ref2.current
		if FFlagBuildExperienceModelPicker then
			GetBuildCreatorCreditRefreshStore(false).refresh()
			return
		end

		creatorCreditStore.refreshQuotaSummary()
			:andThen(function(data)
				if data ~= nil and current == ref2.current then
					setState2(getQuotaBlockReason(data))
				end
			end)
			:catch(function() end)
	end, { creatorCreditStore, if FFlagBuildExperienceModelPicker then data.namedTier else nil })
	if FFlagBuildExperienceModelPicker then
		React.useEffect(function()
			setState2(nil)
			return function()
				ref2.current += 1
			end
		end, { signalState, data.namedTier })
	end
	React.useEffect(
		function()
			if outOfCreditsPromptFailureCount > ref.current then
				ref2.current += 1
				if ref3 then
					ref3.current = result.data(false)
				end
				setState2(data.outOfCreditsPromptFailureReason)
				setState(false)
				callback()
			end
			ref.current = outOfCreditsPromptFailureCount
		end,
		{
			outOfCreditsPromptFailureCount,
			data.outOfCreditsPromptFailureReason,
			callback,
			if FFlagBuildExperienceModelPicker then result else nil,
		}
	)
	if FFlagBuildExperienceModelPicker then
		React.useEffect(function()
			if ref3 and signalState2 ~= ref3.current and result.status(false) == "Ready" then
				setState2(nil)
			end
		end, { signalState2, result })
	end

	local ref4 = React.useRef(data.isAssistantResponding)
	React.useEffect(function()
		if FFlagBuildExperienceModelPicker then
			return
		end
		local v = ref4.current and not data.isAssistantResponding
		ref4.current = data.isAssistantResponding
		if not v then
			return
		end
		local thread = task.delay(CreatorCreditConfig.FIntPostTurnRefreshDelaySeconds, callback)
		return function()
			task.cancel(thread)
		end
	end, { data.isAssistantResponding, callback })

	React.useEffect(function()
		if FFlagBuildExperienceModelPicker then
			return
		end
		if nextResetEligibleTime == nil or nextResetEligibleTime == "" then
			return
		end
		local dateTime = DateTime.fromIsoDate(nextResetEligibleTime)
		if dateTime == nil then
			return
		end
		local duration = math.max(
			1,
			dateTime.UnixTimestamp - DateTime.now().UnixTimestamp + CreatorCreditConfig.FIntResetRefreshBufferSeconds
		)

		local thread = task.delay(duration, callback)
		return function()
			task.cancel(thread)
		end
	end, { nextResetEligibleTime, callback })

	local callback2 = React.useCallback(function()
		callback()
		setState(true)
	end, { callback })
	local openBuyRobuxWebView = useOpenBuyRobuxWebView(callback2)
	if not FFlagBuildExperienceModelPicker then
		useRefreshCreatorCreditOnUnhide(callback)
	end

	local callback3 = React.useCallback(function()
		setState(true)
		if data.onOpenCreatorCreditPage then
			data.onOpenCreatorCreditPage()
		end
	end, { data.onOpenCreatorCreditPage })
	local callback4 = React.useCallback(function()
		setState(true)
	end, {})

	local reason = state2 or getQuotaBlockReason(signalState2)
	local namedTier = data.namedTier

	local cardBuyRobux
	if FFlagBuildExperienceAdsAndRobuxTelemetry then
		cardBuyRobux = creatorCreditCardTelemetry.useCardBuyRobux(
			data.telemetry,
			reason,
			namedTier,
			requiredRobux,
			openBuyRobuxWebView
		)
	end

	local title = localization.buyMoreTitle
	local description = localization.buyMoreDescription
	local buyMoreRobuxCardPrimaryActionText = localization.buyRobux
	local buyMoreRobuxCardSecondaryActionText = localization.viewUsage
	local onPrimaryAction
	if FFlagBuildExperienceAdsAndRobuxTelemetry and cardBuyRobux ~= nil then
		onPrimaryAction = cardBuyRobux
	else
		onPrimaryAction = openBuyRobuxWebView
	end

	local onSecondaryAction = callback3
	local primaryAction = "buy_robux"
	local secondaryAction = "view_usage"
	if reason == "FreeTrialExhausted" then
		title = localization.freeTrialTitle
		description = localization.freeTrialDescription
		buyMoreRobuxCardPrimaryActionText = localization.freeTrialAction
		buyMoreRobuxCardSecondaryActionText = localization.notNow
		onPrimaryAction = callback3
		onSecondaryAction = callback4
		primaryAction = "manage_usage"
		secondaryAction = "not_now"
	elseif reason == "DailyLimitReached" then
		title = localization.dailyLimitTitle
		description = localization.dailyLimitDescription
		buyMoreRobuxCardPrimaryActionText = localization.adjustLimit
		buyMoreRobuxCardSecondaryActionText = localization.notNow
		onPrimaryAction = callback3
		onSecondaryAction = callback4
		primaryAction = "adjust_limit"
		secondaryAction = "not_now"
	elseif reason == "InsufficientRobuxBalance" and requiredRobux ~= nil then
		title = localization.insufficientTitle
		description = localization.insufficientDescription
		buyMoreRobuxCardPrimaryActionText = localization.modelBuyRobux
		buyMoreRobuxCardSecondaryActionText = localization.notNow
		onSecondaryAction = callback4
		secondaryAction = "not_now"
	end

	local hasOnOpenCreatorCreditPage = reason ~= nil and not state and data.onOpenCreatorCreditPage ~= nil

	local cardEvents
	if FFlagBuildExperienceAdsAndRobuxTelemetry then
		cardEvents = creatorCreditCardTelemetry.useCardEvents({
			telemetry = data.telemetry,
			isCardVisible = hasOnOpenCreatorCreditPage,
			reason = reason,
			isPromptFailure = state2 ~= nil,
			namedTier = namedTier,
			requiredRobux = requiredRobux,
			primaryAction = primaryAction,
			onPrimaryAction = onPrimaryAction,
			secondaryAction = secondaryAction,
			onSecondaryAction = onSecondaryAction,
		})
	end

	return {
		showBuyMoreRobuxCard = hasOnOpenCreatorCreditPage,
		buyMoreRobuxCardTitle = title,
		buyMoreRobuxCardDescription = description,
		buyMoreRobuxCardPrimaryActionText = buyMoreRobuxCardPrimaryActionText,
		onBuyMoreRobuxCardPrimaryAction = if cardEvents ~= nil then cardEvents.onPrimaryAction else onPrimaryAction,

		buyMoreRobuxCardSecondaryActionText = buyMoreRobuxCardSecondaryActionText,
		onBuyMoreRobuxCardSecondaryAction =
			if cardEvents ~= nil then cardEvents.onSecondaryAction else onSecondaryAction,
	}
end

return useCreatorCreditChatUpsellViewModel