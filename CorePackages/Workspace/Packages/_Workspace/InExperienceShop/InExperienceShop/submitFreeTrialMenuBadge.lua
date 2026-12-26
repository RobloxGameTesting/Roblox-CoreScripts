local LocalizationService = game:GetService("LocalizationService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Signals = require(parent.Signals)
local Localization = require(parent.AppLocales).Localization
local NotificationsOrchestrator = require(parent.NotificationsOrchestrator)

local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local FIntMaxTrialBadgeImpressions = require(InExperienceShop.Flags.FIntMaxTrialBadgeImpressions)
local FStringTrialBadgeLifecycleKey = require(InExperienceShop.Flags.FStringTrialBadgeLifecycleKey)
local FIntTrialBadgeCooldownSeconds = require(InExperienceShop.Flags.FIntTrialBadgeCooldownSeconds)
local FFlagTrialNotificationBadgeOnStudio = require(InExperienceShop.Flags.FFlagTrialNotificationBadgeOnStudio)
local FFlagEnableActiveFreeTrialShopMenuBadge = require(InExperienceShop.Flags.FFlagEnableActiveFreeTrialShopMenuBadge)
local FFlagEnableRedeemedFreeTrialShopMenuBadge = require(InExperienceShop.Flags.FFlagEnableRedeemedFreeTrialShopMenuBadge)

local Types = require(InExperienceShop.Types)

local effect
local v

local signal, fn = Signals.createSignal(nil)

local function hasTrialToBadge(trialAvailabilities): boolean -- 1 equivalent call inferred from this helper
	if next(trialAvailabilities.available) ~= nil then
		return true
	end

	if FFlagEnableActiveFreeTrialShopMenuBadge and next(trialAvailabilities.active) ~= nil then
		return true
	end
	if FFlagEnableRedeemedFreeTrialShopMenuBadge and next(trialAvailabilities.redeemed) ~= nil then
		return true
	end
	return false
end

local function freeTrialLabel() -- 1 equivalent call inferred from this helper
	return Localization.new(LocalizationService.RobloxLocaleId):Format("Feature.InExperienceShop.Label.FreeTrial")
end

local function shopMenuBadgeText(p)
	local result = NotificationsOrchestrator.getActiveForSlot(NotificationsOrchestrator.SlotId.ShopMenuBadge)(p)

	local handle = signal(p)
	if result == nil or result.payload.slot ~= "ShopMenuBadge" or result.handle ~= handle then
		return nil
	end
	return result.payload.text
end

local function activeHandle() -- 1 equivalent call inferred from this helper
	local result = NotificationsOrchestrator.getActiveForSlot(NotificationsOrchestrator.SlotId.ShopMenuBadge)(false)
	if result == nil or result.payload.slot ~= "ShopMenuBadge" or result.handle ~= signal(false) then
		return nil
	end
	return result.handle
end

local function report(p) -- 4 equivalent calls inferred from this helper
	local handle = activeHandle() -- inferred equivalent call
	if handle == nil then
		return
	end
	NotificationsOrchestrator.report(NotificationsOrchestrator.SlotId.ShopMenuBadge, handle, p)
end

local function reportMounted()
	report({ type = "mounted" }) -- inferred equivalent call
end

local function reportViewed()
	report({ type = "viewed" }) -- inferred equivalent call
end

local function reportActivated()
	if not NotificationsOrchestrator.Flags.FFlagEnableNotificationsOrchestratorUnifiedLogging then
		return
	end
	report({ type = "activated" }) -- inferred equivalent call
end

local function dismiss()
	report({ type = "dismissed", reason = "activated" }) -- inferred equivalent call
end

local function submitFreeTrialMenuBadge() -- 1 equivalent call inferred from this helper
	local v2 = v
	if v2 ~= nil then
		return v2
	end

	local done = false
	local result = getInExperienceShopStore(false)
	effect = Signals.createEffect(function(p)
		local trialAvailabilities = result.getTrialAvailabilities(p)
		if done or not hasTrialToBadge(trialAvailabilities) then -- inferred equivalent call
			return
		end
		local text = freeTrialLabel() -- inferred equivalent call
		done = true
		fn(NotificationsOrchestrator.submit({
			slotId = NotificationsOrchestrator.SlotId.ShopMenuBadge,
			priority = 0,

			enableOnStudio = FFlagTrialNotificationBadgeOnStudio,
			lifecycleKey = FStringTrialBadgeLifecycleKey,
			lifecyclePolicy = {
				frequency = {
					maxImpressions = FIntMaxTrialBadgeImpressions,
					window = "forever",
					cooldownSeconds = FIntTrialBadgeCooldownSeconds,
				},
			},
			source = "GamePassFreeTrial",
			slotDisplayPayload = {
				slot = "ShopMenuBadge",
				text = text,
			},
		}))
	end)

	v = shopMenuBadgeText
	return shopMenuBadgeText
end

return setmetatable({
	reportMounted = reportMounted,
	reportViewed = reportViewed,
	reportActivated = reportActivated,
	dismiss = dismiss,
}, {
	__call = function(self)
		return submitFreeTrialMenuBadge() -- inferred equivalent call
	end,
})