local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local HttpService = game:GetService("HttpService")
local LocalizationService = game:GetService("LocalizationService")

local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local NumberLocalization = require(parent.Localization).NumberLocalization
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local CreatorCreditBalanceChipView = require(script.Parent.CreatorCreditBalanceChipView)
local useOpenBuyRobuxWebView = require(script.Parent.Parent.useOpenBuyRobuxWebView)
local FFlagBuildExperienceModelPicker = require(BuildExperience.Flags.FFlagBuildExperienceModelPicker)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local GetBuildCreatorCreditRefreshStore = require(BuildExperience.Stores.GetBuildCreatorCreditRefreshStore)
local sendBuildExperienceEvent = require(BuildExperience.Telemetry.sendBuildExperienceEvent)

local function formatBalance(robuxBalance: number) -- 1 equivalent call inferred from this helper
	return NumberLocalization.localize(
		string.format("%.0f", math.floor(robuxBalance)),
		LocalizationService.RobloxLocaleId
	)
end

local function useCreatorCreditBalanceChipViewModel()
	local creatorCreditStore = CreatorCredit.getCreatorCreditStore(false)
	local quotaSummary = React.useMemo(function()
		return creatorCreditStore.getQuotaSummary()
	end, { creatorCreditStore })
	local signalState = SignalsReact.useSignalState(quotaSummary.data)
	local callback = React.useCallback(function()
		if FFlagBuildExperienceModelPicker then
			GetBuildCreatorCreditRefreshStore(false).refresh()
			return
		end
		creatorCreditStore.refreshQuotaSummary():catch(function() end)
	end, { creatorCreditStore })
	local openBuyRobuxWebView = useOpenBuyRobuxWebView(callback)

	local v = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useCallback(function()
			local guid = HttpService:GenerateGUID(false)
			sendBuildExperienceEvent("BUY_ROBUX_CLICK", {}, {
				context = "creator_credit_balance_chip",
				isInExperience = game.GameId == 0 and "false" or "true",
				buyRobuxAttemptId = guid,
			})
			openBuyRobuxWebView({ id = guid, context = "creator_credit_balance_chip" })
		end, { openBuyRobuxWebView })
		else nil

	return {
		balanceText = if signalState ~= nil then formatBalance(signalState.robuxBalance) else nil, -- inferred equivalent call
		onActivated = if FFlagBuildExperienceAdsAndRobuxTelemetry and v ~= nil then v else openBuyRobuxWebView,
	}
end

return useCreatorCreditBalanceChipViewModel