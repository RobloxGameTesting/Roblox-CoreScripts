local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Signals = require(parent.Signals)
local NotificationsOrchestrator = require(parent.NotificationsOrchestrator)

local marketplaceUnifiedItemType = require(parent.AvatarExperienceAnalytics).UnifiedEventLogEnums.MarketplaceUnifiedItemType
local InExperienceOffers = require(parent.InExperienceOffers)

local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local GetShopGlobalIconStore = require(InExperienceShop.Stores.GetShopGlobalIconStore)
local FFlagEnableExperienceShopGlobalIcon = require(InExperienceShop.Flags.FFlagEnableExperienceShopGlobalIcon)
local hasRedeemedTrialWithinWindow = require(InExperienceShop.Utils.hasRedeemedTrialWithinWindow)

local Types = require(InExperienceShop.Types)

local maxImpressions = game:DefineFastInt("MaxTrialAvailableTooltipImpressions", 5)

local lifecycleKey = game:DefineFastString("TrialAvailableTooltipLifecycleKey", "trial-available-tooltip")
local cooldownSeconds = game:DefineFastInt("TrialAvailableTooltipCooldownSeconds", 86400)
local delayMs = game:DefineFastInt("TrialAvailableTooltipDelayMs", 500)
local durationMs = game:DefineFastInt("TrialAvailableTooltipDurationMs", 7000)

local FFlagEnableRedeemedFreeTrialTooltip = require(InExperienceShop.Flags.FFlagEnableRedeemedFreeTrialTooltip)
local FFlagEnableActiveFreeTrialTooltip = require(InExperienceShop.Flags.FFlagEnableActiveFreeTrialTooltip)
local defineFastFlag = game:DefineFastFlag("TrialNotificationTooltipOnStudio", false)
local maxImpressions2 = game:DefineFastInt("MaxRecentlyRedeemedTooltipImpressions", 5)

local v = {
	lifecycleKey = lifecycleKey,
	maxImpressions = maxImpressions,
	cooldownSeconds = cooldownSeconds,
	delayMs = delayMs,
	durationMs = durationMs, titleKey = "Feature.InExperienceShop.Label.HaveTrial", actionTextKey = "Feature.InExperienceShop.Label.TryNow", source = "GamePassTrialAvailableTooltip",
	action = "openShop",
}

local v2 = {
	lifecycleKey = game:DefineFastString("TrialRecentlyRedeemedTooltipLifecycleKey", "trial-recently-redeemed-tooltip"),

	maxImpressions = maxImpressions2,
	cooldownSeconds = game:DefineFastInt("RecentlyRedeemedTooltipCooldownSeconds", 86400),

	delayMs = game:DefineFastInt("TrialRecentlyRedeemedTooltipDelayMs", 500),

	durationMs = game:DefineFastInt("TrialRecentlyRedeemedTooltipDurationMs", 7000),
	titleKey = "Feature.InExperienceShop.Tooltip.RecentlyRedeemed",
	actionTextKey = "Feature.InExperienceShop.Label.BuyGamePass",
	source = "GamePassTrialRecentlyRedeemedTooltip",
	action = "promptGamePassPurchase",
}

local function asTooltipSlot(slot: string): string -- 5 equivalent calls inferred from this helper
	return slot
end

local effect
local v3
local currentTooltipSlot

local signal, fn = Signals.createSignal(nil)

local lastValue
local lastValue2

local delayMs2 = 0
local durationMs2 = 0
local action = "openShop"

local gamePassId

local function hasAvailableTrial(trialAvailabilities): boolean -- 1 equivalent call inferred from this helper
	local _, value = next(trialAvailabilities.available)
	return value == true
end

local function hasActiveTrial(trialAvailabilities): boolean -- 2 equivalent calls inferred from this helper
	local _, value = next(trialAvailabilities.active)
	return value == true
end

local function firstRedeemedGamePassId(trialAvailabilities)
	for k, v in trialAvailabilities.redeemed do
		if hasRedeemedTrialWithinWindow({ [k] = v }) then
			return v.gamePassId
		end
	end
	return nil
end

local function firstActiveGamePassId(trialAvailabilities) -- 1 equivalent call inferred from this helper
	local key, value = next(trialAvailabilities.active)
	if value ~= true then
		return nil
	end
	return key
end

local function selectCampaign(trialAvailabilities) -- 1 equivalent call inferred from this helper
	if FFlagEnableActiveFreeTrialTooltip and hasActiveTrial(trialAvailabilities) then -- inferred equivalent call
		return v2
	end
	if FFlagEnableRedeemedFreeTrialTooltip and hasRedeemedTrialWithinWindow(trialAvailabilities.redeemed) then
		return v2
	elseif hasAvailableTrial(trialAvailabilities) then -- inferred equivalent call
		return v
	end
	return nil
end

local function chooseSlot(p)
	local isShopAvailable = InExperienceOffers.getOffersStore(false).getIsShopAvailable(p)
	if not FFlagEnableExperienceShopGlobalIcon then
		return isShopAvailable and "EducationTooltipOnHamburger" or nil
	end

	if GetShopGlobalIconStore(false).getEnabled(p) then
		return "EducationTooltipOnShopIcon"
	end

	local result = getInExperienceShopStore(false)
	if result.getLoading(p) or result.getGlobalIconBackendEnabled(p) then
		return nil
	end
	return isShopAvailable and "EducationTooltipOnHamburger" or nil
end

local function submitTooltip(slotId: string, campaign, itemId: string?)
	local slotDisplayPayload
	if slotId == "EducationTooltipOnShopIcon" then
		slotDisplayPayload = {
			slot = "EducationTooltipOnShopIcon",
			title = campaign.titleKey,
			actionText = campaign.actionTextKey,
		}
	else
		slotDisplayPayload = {
			slot = "EducationTooltipOnHamburger",
			title = campaign.titleKey,
			actionText = campaign.actionTextKey,
		}
	end
	local state = {
		slotId = slotId,
		priority = 0,
		lifecycleKey = campaign.lifecycleKey,
		lifecyclePolicy = {
			frequency = {
				maxImpressions = campaign.maxImpressions,
				window = "forever",
				cooldownSeconds = campaign.cooldownSeconds,
			},
			visibility = {
				delayMs = campaign.delayMs,
				autoDismissAfterMs = campaign.durationMs,
			},
		},
		source = campaign.source,
		slotDisplayPayload = slotDisplayPayload,
		itemId = itemId,
		itemType = if itemId ~= nil then marketplaceUnifiedItemType.GAME_PASS else nil,
	}
	if defineFastFlag then
		state.enableOnStudio = true
	end

	state.suppressWhileInExperienceShopOpen = true
	return NotificationsOrchestrator.submit(state)
end

local function readActiveTooltip(slot: string, p)
	local result = NotificationsOrchestrator.getActiveForSlot(slot)(p)

	local handle = signal(p)
	if result == nil or result.handle ~= handle or result.payload.slot ~= slot then
		return nil
	end
	local payload = result.payload
	return {
		slot = slot,
		title = payload.title or "",
		actionText = payload.actionText or "",
		delayMs = delayMs2,
		durationMs = durationMs2,
		action = action,
		gamePassId = gamePassId,
	}
end

local function activeHandle() -- 1 equivalent call inferred from this helper
	local currentTooltipSlot2 = currentTooltipSlot
	if currentTooltipSlot2 == nil or readActiveTooltip(asTooltipSlot(currentTooltipSlot2), false) == nil then -- inferred equivalent call
		return nil
	end
	return signal(false)
end

local function isTrialTooltipShowing(p): boolean
	local currentTooltipSlot2 = currentTooltipSlot
	if currentTooltipSlot2 == nil then
		signal(p)
		return false
	end
	return readActiveTooltip(asTooltipSlot(currentTooltipSlot2), p) ~= nil -- inferred equivalent call
end

local function getActiveTooltip(p)
	local currentTooltipSlot2 = currentTooltipSlot
	if currentTooltipSlot2 == nil then
		signal(p)
		return nil
	end
	return readActiveTooltip(asTooltipSlot(currentTooltipSlot2), p) -- inferred equivalent call
end

local function isShowingOnSlot(slot: string, p): boolean -- 2 equivalent calls inferred from this helper
	local hasActiveTooltip = readActiveTooltip(slot, p) ~= nil
	return currentTooltipSlot == slot and hasActiveTooltip
end

local function isHamburgerTooltipShowing(p)
	return isShowingOnSlot("EducationTooltipOnHamburger", p) -- inferred equivalent call
end

local function isShopIconTooltipShowing(p)
	return isShowingOnSlot("EducationTooltipOnShopIcon", p) -- inferred equivalent call
end

local function report(p)
	local currentTooltipSlot2 = currentTooltipSlot
	local result = activeHandle() -- inferred equivalent call
	if currentTooltipSlot2 == nil or result == nil then
		return
	end
	if p.type == "mounted" then
		if lastValue == result then
			return
		end
		lastValue = result
	elseif p.type == "viewed" then
		if lastValue2 == result then
			return
		end
		lastValue2 = result
	end
	NotificationsOrchestrator.report(asTooltipSlot(currentTooltipSlot2), result, p) -- inferred equivalent call
end

local function reportMounted()
	report({ type = "mounted" })
end

local function reportViewed()
	report({ type = "viewed" })
end

local function reportActivated()
	report({ type = "activated" })
end

local flag = false

local function dismiss(reason)
	flag = true
	report({ type = "dismissed", reason = if reason ~= nil then reason else "activated" })
end

local function submitFreeTrialTooltips() -- 1 equivalent call inferred from this helper
	local v = v3
	if v ~= nil then
		return v
	end

	local done = false
	local result = getInExperienceShopStore(false)
	effect = Signals.createEffect(function(p)
		local trialAvailabilities = result.getTrialAvailabilities(p)
		local campaign = selectCampaign(trialAvailabilities) -- inferred equivalent call
		if flag or done or campaign == nil then
			return
		end
		local slot = chooseSlot(p)
		if slot == nil then
			return
		end
		done = true
		local tooltipSlot = asTooltipSlot(slot) -- inferred equivalent call
		currentTooltipSlot = tooltipSlot

		delayMs2 = campaign.delayMs
		durationMs2 = campaign.durationMs
		action = campaign.action
		if campaign.action ~= "promptGamePassPurchase" then
			gamePassId = nil
		elseif FFlagEnableActiveFreeTrialTooltip and hasActiveTrial(trialAvailabilities) then -- inferred equivalent call
			gamePassId = firstActiveGamePassId(trialAvailabilities) -- inferred equivalent call
		else
			gamePassId = firstRedeemedGamePassId(trialAvailabilities)
		end
		fn(submitTooltip(tooltipSlot, campaign, gamePassId))
	end)

	v3 = isTrialTooltipShowing
	return isTrialTooltipShowing
end

return setmetatable({
	reportMounted = reportMounted,
	reportViewed = reportViewed,
	reportActivated = reportActivated,
	dismiss = dismiss,
	getActiveTooltip = getActiveTooltip,
	isHamburgerTooltipShowing = isHamburgerTooltipShowing,
	isShopIconTooltipShowing = isShopIconTooltipShowing,
}, {
	__call = function(self)
		return submitFreeTrialTooltips() -- inferred equivalent call
	end,
})