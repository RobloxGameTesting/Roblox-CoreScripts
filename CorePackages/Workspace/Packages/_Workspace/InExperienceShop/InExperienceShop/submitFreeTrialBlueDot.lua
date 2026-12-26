local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Signals = require(parent.Signals)
local NotificationsOrchestrator = require(parent.NotificationsOrchestrator)
local InExperienceOffers = require(parent.InExperienceOffers)

local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local GetShopGlobalIconStore = require(InExperienceShop.Stores.GetShopGlobalIconStore)
local FIntMaxTrialBlueDotImpressions = require(InExperienceShop.Flags.FIntMaxTrialBlueDotImpressions)
local FIntMaxRedeemedTrialBlueDotImpressions = require(InExperienceShop.Flags.FIntMaxRedeemedTrialBlueDotImpressions)
local FStringAvailableTrialBlueDotLifecycleKey = require(InExperienceShop.Flags.FStringAvailableTrialBlueDotLifecycleKey)
local FStringRedeemedTrialBlueDotLifecycleKey = require(InExperienceShop.Flags.FStringRedeemedTrialBlueDotLifecycleKey)
local FIntTrialBlueDotCooldownSeconds = require(InExperienceShop.Flags.FIntTrialBlueDotCooldownSeconds)
local FIntRedeemedTrialBlueDotCooldownSeconds = require(InExperienceShop.Flags.FIntRedeemedTrialBlueDotCooldownSeconds)
local FFlagEnableExperienceShopGlobalIcon = require(InExperienceShop.Flags.FFlagEnableExperienceShopGlobalIcon)
local FFlagTrialNotificationBlueDotOnStudio = require(InExperienceShop.Flags.FFlagTrialNotificationBlueDotOnStudio)
local FFlagEnableActiveFreeTrialBlueDot = require(InExperienceShop.Flags.FFlagEnableActiveFreeTrialBlueDot)
local FFlagEnableRedeemedFreeTrialBlueDot = require(InExperienceShop.Flags.FFlagEnableRedeemedFreeTrialBlueDot)
local hasRedeemedTrialWithinWindow = require(InExperienceShop.Utils.hasRedeemedTrialWithinWindow)

local Types = require(InExperienceShop.Types)

local v = {
	lifecycleKey = FStringRedeemedTrialBlueDotLifecycleKey,
	maxImpressions = FIntMaxRedeemedTrialBlueDotImpressions,
	cooldownSeconds = FIntRedeemedTrialBlueDotCooldownSeconds,
}

local byTrialKind = {
	available = {
		lifecycleKey = FStringAvailableTrialBlueDotLifecycleKey,
		maxImpressions = FIntMaxTrialBlueDotImpressions,
		cooldownSeconds = FIntTrialBlueDotCooldownSeconds,
	},
	active = v,
	redeemed = v,
}

local function asBlueDotSlot(slot: string): string -- 1 equivalent call inferred from this helper
	return slot
end

local function asTrialKind(p: string): string -- 1 equivalent call inferred from this helper
	return p
end

local effect
local v2
local signal, fn = Signals.createSignal(nil)

local lastHandle
local lastHandle2

local function trialKind(trialAvailabilities): string? -- 1 equivalent call inferred from this helper
	if FFlagEnableActiveFreeTrialBlueDot and next(trialAvailabilities.active) ~= nil then
		return "active"
	end
	if FFlagEnableRedeemedFreeTrialBlueDot and hasRedeemedTrialWithinWindow(trialAvailabilities.redeemed) then
		return "redeemed"
	end
	if next(trialAvailabilities.available) ~= nil then
		return "available"
	end
	return nil
end

local function chooseSlot(p)
	local isShopAvailable = InExperienceOffers.getOffersStore(false).getIsShopAvailable(p)
	if not FFlagEnableExperienceShopGlobalIcon then
		return isShopAvailable and "HamburgerBlueDot" or nil
	end

	if GetShopGlobalIconStore(false).getEnabled(p) then
		return "ShopIconBlueDot"
	end

	local result = getInExperienceShopStore(false)
	if result.getLoading(p) or result.getGlobalIconBackendEnabled(p) then
		return nil
	end
	return isShopAvailable and "HamburgerBlueDot" or nil
end

local function submitBlueDot(slotId: string, trialKind2: string)
	local lifecycle = NotificationsOrchestrator.getSlotConfig(slotId).lifecycle
	local visibility = if lifecycle ~= nil then lifecycle.visibility else nil

	local slotDisplayPayload
	if slotId == "ShopIconBlueDot" then
		slotDisplayPayload = { slot = "ShopIconBlueDot" }
	else
		slotDisplayPayload = { slot = "HamburgerBlueDot" }
	end
	local entry = byTrialKind[trialKind2]
	return NotificationsOrchestrator.submit({
		slotId = slotId,
		priority = 0,
		lifecycleKey = entry.lifecycleKey,
		lifecyclePolicy = {
			frequency = {
				maxImpressions = entry.maxImpressions,
				window = "forever",
				cooldownSeconds = entry.cooldownSeconds,
			},
			visibility = visibility,
		},
		source = "GamePassFreeTrialBlueDot",
		slotDisplayPayload = slotDisplayPayload,
		enableOnStudio = FFlagTrialNotificationBlueDotOnStudio,
	})
end

local function isActiveNotification(p: string, p2): boolean -- 3 equivalent calls inferred from this helper
	local result = signal(p2)
	local result2 = NotificationsOrchestrator.getActiveForSlot(p)(p2)
	return result ~= nil
		and result.slotId == p
		and result2 ~= nil
		and result2.payload.slot == p
		and result2.handle == result.handle
end

local function activeHandle() -- 1 equivalent call inferred from this helper
	local result = signal(false)
	if result == nil or not isActiveNotification(result.slotId, false) then -- inferred equivalent call
		return nil
	end
	return result.handle
end

local function isTrialBlueDotShowing(p)
	local result = signal(p)
	if result == nil then
		return false
	end
	return isActiveNotification(result.slotId, p) -- inferred equivalent call
end

local function isShowingOnSlot(p: string, p2) -- 2 equivalent calls inferred from this helper
	return isActiveNotification(p, p2) -- inferred equivalent call
end

local function isHamburgerBlueDotShowing(p)
	return isShowingOnSlot("HamburgerBlueDot", p) -- inferred equivalent call
end

local function isShopIconBlueDotShowing(p)
	return isShowingOnSlot("ShopIconBlueDot", p) -- inferred equivalent call
end

local function report(p)
	local result = signal(false)
	local handle = activeHandle() -- inferred equivalent call
	if result == nil or handle == nil then
		return
	end
	if p.type == "mounted" then
		if lastHandle == handle then
			return
		end
		lastHandle = handle
	elseif p.type == "viewed" then
		if lastHandle2 == handle then
			return
		end
		lastHandle2 = handle
	end
	NotificationsOrchestrator.report(result.slotId, handle, p)
end

local function reportMounted()
	report({ type = "mounted" })
end

local function reportViewed()
	report({ type = "viewed" })
end

local function reportActivated()
	if not NotificationsOrchestrator.Flags.FFlagEnableNotificationsOrchestratorUnifiedLogging then
		return
	end
	report({ type = "activated" })
end

local flag = false

local function dismiss()
	flag = true
	report({ type = "dismissed", reason = "activated" })
end

local function submitFreeTrialBlueDot() -- 1 equivalent call inferred from this helper
	local v = v2
	if v ~= nil then
		return v
	end

	local done = false
	local result = getInExperienceShopStore(false)
	effect = Signals.createEffect(function(p)
		local trialAvailabilities = result.getTrialAvailabilities(p)
		if flag or done then
			return
		end
		local trialKind2 = trialKind(trialAvailabilities) -- inferred equivalent call
		if trialKind2 == nil then
			return
		end
		local slot = chooseSlot(p)
		if slot == nil then
			return
		end
		done = true
		local slotId = asBlueDotSlot(slot) -- inferred equivalent call
		local trialKind3 = asTrialKind(trialKind2) -- inferred equivalent call
		fn({
			slotId = slotId,
			handle = submitBlueDot(slotId, trialKind3),
		})
	end)

	v2 = isTrialBlueDotShowing
	return isTrialBlueDotShowing
end

return setmetatable({
	reportMounted = reportMounted,
	reportViewed = reportViewed,
	reportActivated = reportActivated,
	dismiss = dismiss,
	isHamburgerBlueDotShowing = isHamburgerBlueDotShowing,
	isShopIconBlueDotShowing = isShopIconBlueDotShowing,
}, {
	__call = function(self)
		return submitFreeTrialBlueDot() -- inferred equivalent call
	end,
})