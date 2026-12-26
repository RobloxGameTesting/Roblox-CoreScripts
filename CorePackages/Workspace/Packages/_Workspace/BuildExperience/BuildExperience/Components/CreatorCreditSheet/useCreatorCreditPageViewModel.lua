local HttpService = game:GetService("HttpService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local CreatorCreditConfig = require(BuildExperience.CreatorCreditConfig)
local CreatorCreditPageView = require(script.Parent.CreatorCreditPageView)
local DailyLimitBottomSheet = require(script.Parent.DailyLimitBottomSheet)
local getHoursUntilReset = require(script.Parent.getHoursUntilReset)
local useOpenBuyRobuxWebView = require(script.Parent.useOpenBuyRobuxWebView)
local useRefreshCreatorCreditOnUnhide = require(script.Parent.useRefreshCreatorCreditOnUnhide)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local GetBuildCreatorCreditRefreshStore = require(BuildExperience.Stores.GetBuildCreatorCreditRefreshStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local DataStatus = DataHydration.DataStatus

local function getIsInExperience(): string -- 7 equivalent calls inferred from this helper
	return game.GameId == 0 and "false" or "true"
end

local function addSaveFailureParameters(parameters, p)
	local v = if type(p) == "table" then p else nil
	local responseCode = if v ~= nil then tonumber(v.responseCode) else nil
	local response = if v ~= nil and type(v.response) == "table" then v.response else nil

	local statusCode = if response ~= nil then tonumber(response.statusCode) else nil
	if responseCode ~= nil then
		parameters.errorCode = tostring(responseCode)
	end
	if statusCode ~= nil then
		parameters.httpStatus = tostring(statusCode)
	end
end

local function getLimitParameters(dailyLimit: number?, p, p2)
	local limitParameters = {
		isInExperience = getIsInExperience(), -- inferred equivalent call
		limitType = dailyLimit ~= nil and "custom" or "none",
		previousLimitType = p.dailyLimitSet and "custom" or "none",
	}
	if dailyLimit ~= nil then
		limitParameters.dailyLimit = tostring(dailyLimit)
	end
	if p.dailyLimitSet then
		limitParameters.previousDailyLimit = tostring(p.dailyLimit)
	end
	addSaveFailureParameters(limitParameters, p2)
	return limitParameters
end

local function getToggleParameters(additionalUsageEnabled: boolean, p) -- 1 equivalent call inferred from this helper
	local toggleParameters = {
		isInExperience = getIsInExperience(), -- inferred equivalent call
		enabled = additionalUsageEnabled and "true" or "false",
	}
	addSaveFailureParameters(toggleParameters, p)
	return toggleParameters
end

local function useCreatorCreditPageViewModel()
	local creatorCreditStore = CreatorCredit.getCreatorCreditStore(false)

	local quotaSummary = React.useMemo(function()
		return creatorCreditStore.getQuotaSummary()
	end, { creatorCreditStore })
	local dailyLimit = React.useMemo(function()
		return creatorCreditStore.getDailyLimit()
	end, { creatorCreditStore })
	local signalState = SignalsReact.useSignalState(quotaSummary.data)
	local signalState2 = SignalsReact.useSignalState(dailyLimit.data)
	local signalState3 = SignalsReact.useSignalState(dailyLimit.status)
	local v = signalState2 or (if signalState then signalState.limitSettings else nil)
	local robuxBalance = if signalState then signalState.robuxBalance else 0
	local robuxSpentToday = if signalState then signalState.robuxSpentToday else 0
	local additionalUsageEnabled = if v then v.additionalUsageEnabled else false
	local dailyLimit2 = if v and v.dailyLimitSet then v.dailyLimit else nil
	local hasLimitConfigured = v ~= nil
	local flag = signalState3 == DataStatus.Ready and signalState2 ~= nil

	local isOpen, setIsOpen = React.useState(false)
	local isSaving, setIsSaving = React.useState(false)
	local state, setState = React.useState(false)
	local ref = React.useRef(0)

	local callback = React.useCallback(function()
		ref.current += 1
		setIsSaving(true)
		setState(false)
		return ref.current
	end, {})
	local callback2 = React.useCallback(function(current: number, flag: boolean)
		if ref.current ~= current then
			return
		end
		setIsSaving(false)
		setState(flag)
	end, {})

	local onToggleAdditional = React.useCallback(function(additionalUsageEnabled: boolean)
		if not flag or isSaving or v == nil then
			return
		elseif FFlagBuildExperienceAdsAndRobuxTelemetry then
			sendBuildExperienceEvent("CREATOR_CREDIT_ADDITIONAL_USAGE_TOGGLE", {}, {
				isInExperience = getIsInExperience(), -- inferred equivalent call
				enabled = additionalUsageEnabled and "true" or "false",
			})
		end
		local result = callback()

		creatorCreditStore.setDailyLimit({
			additionalUsageEnabled = additionalUsageEnabled,
			dailyLimitSet = v.dailyLimitSet,
			dailyLimit = v.dailyLimit,
		}):andThen(function()
			if FFlagBuildExperienceAdsAndRobuxTelemetry then
				sendBuildExperienceEvent(
					"CREATOR_CREDIT_ADDITIONAL_USAGE_TOGGLE_SUCCESS",
					{},
					{
						isInExperience = getIsInExperience(), -- inferred equivalent call
						enabled = additionalUsageEnabled and "true" or "false",
					}
				)
			end
			callback2(result, false)
		end)
			:catch(function(err)
				if FFlagBuildExperienceAdsAndRobuxTelemetry then
					sendBuildExperienceEvent(
						"CREATOR_CREDIT_ADDITIONAL_USAGE_TOGGLE_FAILURE",
						{},
						getToggleParameters(additionalUsageEnabled, err) -- inferred equivalent call
					)
				end
				callback2(result, true)
			end)
	end, { callback, creatorCreditStore, callback2, isSaving, v, flag })
	local onOpenLimitSheet = React.useCallback(
		function()
			if flag and not isSaving then
				if FFlagBuildExperienceAdsAndRobuxTelemetry then
					sendBuildExperienceEvent("CREATOR_CREDIT_LIMIT_SHEET_OPEN", {}, {
						isInExperience = getIsInExperience(), -- inferred equivalent call
						mode = dailyLimit2 ~= nil and "manage" or "set",
					})
				end
				setState(false)
				setIsOpen(true)
			end
		end,
		{
			isSaving,
			flag,
			if FFlagBuildExperienceAdsAndRobuxTelemetry then dailyLimit2 else nil,
		}
	)
	local onConfirm = React.useCallback(function(dailyLimit: number?)
		if not flag or isSaving or v == nil then
			return
		end
		local v2 = v
		local current = callback()

		creatorCreditStore.setDailyLimit({
			additionalUsageEnabled = v.additionalUsageEnabled,
			dailyLimitSet = dailyLimit ~= nil,
			dailyLimit = dailyLimit or 0,
		}):andThen(function()
			if FFlagBuildExperienceAdsAndRobuxTelemetry then
				sendBuildExperienceEvent(
					"CREATOR_CREDIT_LIMIT_SAVE_SUCCESS",
					{},
					getLimitParameters(dailyLimit, v2)
				)
			end
			if ref.current == current then
				callback2(current, false)
				setIsOpen(false)
			end
		end)
			:catch(function(err)
				if FFlagBuildExperienceAdsAndRobuxTelemetry then
					sendBuildExperienceEvent(
						"CREATOR_CREDIT_LIMIT_SAVE_FAILURE",
						{},
						getLimitParameters(dailyLimit, v2, err)
					)
				end
				callback2(current, true)
			end)
	end, { callback, creatorCreditStore, callback2, isSaving, v, flag })
	local onCancel = React.useCallback(function()
		if FFlagBuildExperienceAdsAndRobuxTelemetry and not isSaving then
			sendBuildExperienceEvent("CREATOR_CREDIT_LIMIT_SHEET_CANCEL", {}, { isInExperience = getIsInExperience() }) -- inferred equivalent call
		end
		setIsOpen(false)
	end, { if FFlagBuildExperienceAdsAndRobuxTelemetry then isSaving else nil })
	local callback3 = React.useCallback(function()
		if FFlagBuildExperienceModelPicker then
			GetBuildCreatorCreditRefreshStore(false).refresh()
			return
		end
		creatorCreditStore.refreshQuotaSummary():catch(function() end)
	end, { creatorCreditStore })
	local openBuyRobuxWebView = useOpenBuyRobuxWebView(callback3)

	local v2 = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useCallback(function()
			local guid = HttpService:GenerateGUID(false)
			sendBuildExperienceEvent("BUY_ROBUX_CLICK", {}, {
				context = "creator_credit_page",
				isInExperience = getIsInExperience(), -- inferred equivalent call
				buyRobuxAttemptId = guid,
			})
			openBuyRobuxWebView({ id = guid, context = "creator_credit_page" })
		end, { openBuyRobuxWebView })
		else nil

	if FFlagBuildExperienceModelPicker then
		React.useEffect(function()
			return GetBuildCreatorCreditRefreshStore(false).acquire()
		end, {})
	else
		useRefreshCreatorCreditOnUnhide(callback3)
	end

	return {
		pageProps = {
			dailyPctUsed = if signalState then signalState.freeTrialPctUsed else 0,
			resetHours = if signalState then getHoursUntilReset(signalState.nextResetEligibleTime) else nil,
			resetPeriod = if signalState then signalState.freeTrialResetPeriod else nil,
			additionalEnabled = additionalUsageEnabled,
			dailyLimit = dailyLimit2,
			hasLimitConfigured = hasLimitConfigured,
			additionalUsed = robuxSpentToday,
			robuxAvailable = robuxBalance,
			settingsDisabled = not flag or isSaving,
			settingsError = state or signalState3 == DataStatus.Failed,
			showBuyRobux = signalState ~= nil
				and signalState.freeTrialRemaining <= 0
				and signalState.robuxBalance < CreatorCreditConfig.FIntMinimumUsableRobuxBalance,
			onToggleAdditional = onToggleAdditional,
			onOpenLimitSheet = onOpenLimitSheet,
			onOpenBuyRobux = if FFlagBuildExperienceAdsAndRobuxTelemetry and v2 ~= nil then v2 else openBuyRobuxWebView,
		},

		limitSheetProps = {
			isOpen = isOpen,
			initialValue = dailyLimit2,
			initialIsNoLimit = hasLimitConfigured and dailyLimit2 == nil,
			additionalUsed = robuxSpentToday,
			isSaving = isSaving,
			saveError = state,
			onConfirm = onConfirm,
			onCancel = onCancel,
		},
	}
end

return useCreatorCreditPageViewModel