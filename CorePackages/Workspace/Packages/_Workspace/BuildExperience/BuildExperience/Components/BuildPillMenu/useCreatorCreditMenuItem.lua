local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalizationService = game:GetService("LocalizationService")

local Foundation = require(parent.Foundation)
local NumberLocalization = require(parent.Localization).NumberLocalization
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local CreatorCredit = require(parent.DataHydration.CreatorCredit)
local getCreatorCreditStore = CreatorCredit.getCreatorCreditStore
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local IconName = Foundation.Enums.IconName

local function formatNumber(value: number) -- 3 equivalent calls inferred from this helper
	return NumberLocalization.localize(string.format("%.0f", math.floor(value)), LocalizationService.RobloxLocaleId)
end

local function useCreatorCreditMenuItem(p)
	local onOpenCreatorCreditPage = if p ~= nil then p.onOpenCreatorCreditPage else nil

	local activate = React.useCallback(function()
		if onOpenCreatorCreditPage then
			onOpenCreatorCreditPage()
		end
	end, { onOpenCreatorCreditPage })

	local creatorCreditStore = getCreatorCreditStore(false)
	local quotaSummary = React.useMemo(function()
		return creatorCreditStore.getQuotaSummary()
	end, { creatorCreditStore })
	local signalState = SignalsReact.useSignalState(quotaSummary.data)
	local localization = useLocalization({
		menuItem = LocalizationStrings.CREATOR_CREDIT_MENU_ITEM,
		usage = if signalState == nil then nil
			elseif signalState.freeTrialPctUsed < 100 or not signalState.limitSettings.additionalUsageEnabled then {
				LocalizationStrings.CREATOR_CREDIT_PERCENT_USED,
				PERCENT = math.clamp(math.floor(signalState.freeTrialPctUsed + 0.5), 0, 100),
			}
			elseif signalState.limitSettings.dailyLimitSet then {
				LocalizationStrings.CREATOR_CREDIT_ROBUX_USAGE,
				USED = formatNumber(signalState.robuxSpentToday), -- inferred equivalent call
				LIMIT = formatNumber(signalState.limitSettings.dailyLimit), -- inferred equivalent call
			}
			else {
				LocalizationStrings.CREATOR_CREDIT_USAGE_USED,
				USED = formatNumber(signalState.robuxSpentToday), -- inferred equivalent call
			},
	})
	local menuItem = localization.menuItem

	local item = React.useMemo(function()
		local trailing
		if signalState ~= nil then
			local robux
			if signalState.freeTrialPctUsed >= 100 and signalState.limitSettings.additionalUsageEnabled then
				robux = IconName.Robux
			end
			local usage = localization.usage or ""
			trailing = {
				type = "Badge",
				icon = robux,
				text = usage,
			}
		end
		return {
			id = "creator-credit-ai-usage",
			text = menuItem,
			trailing = trailing,
		}
	end, { signalState, localization, menuItem })

	return {
		item = item,
		activate = activate,
	}
end

return {
	useCreatorCreditMenuItem = useCreatorCreditMenuItem,
	ITEM_ID = "creator-credit-ai-usage",
}