local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Signals = require(parent.Signals)
local NotificationsOrchestrator = require(parent.NotificationsOrchestrator)

local marketplaceUnifiedItemType = require(parent.AvatarExperienceAnalytics).UnifiedEventLogEnums.MarketplaceUnifiedItemType

local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)
local FFlagEnableNotificationsBuyModalSurface = require(InExperienceShop.Flags.FFlagEnableNotificationsBuyModalSurface)
local FFlagFreeTrialChipBuyAnimation = require(InExperienceShop.Flags.FFlagFreeTrialChipBuyAnimation)
local FFlagTrialNotificationTopBarChipOnStudio = require(InExperienceShop.Flags.FFlagTrialNotificationTopBarChipOnStudio)
local FIntFreeTrialUpsellTimerSecs = require(InExperienceShop.Flags.FIntFreeTrialUpsellTimerSecs)
local FIntFreeTrialUpsellAutoDismissAfterSecs = require(InExperienceShop.Flags.FIntFreeTrialUpsellAutoDismissAfterSecs)

local FreeTrialTopBarChip = NotificationsOrchestrator.SlotId.FreeTrialTopBarChip

local fn
local done = false
local lastValue
local lastValue2
local signal, fn2 = Signals.createSignal(nil)
local signal2, fn3 = Signals.createSignal("active")
local fn4, fn5, fn6, fn7

if FFlagFreeTrialChipBuyAnimation then
	fn4, fn5 = Signals.createSignal(false)
	fn6, fn7 = Signals.createSignal(nil)
else
	fn4 = function(_): boolean
		return false
	end
	fn5 = function(_) end
	fn6 = function(_)
		return nil
	end
	fn7 = function(_) end
end
local thread
local thread2
local count = 0

local v
local gamePassId
local gamePassId2

local function cancelUpsellTimer() -- 2 equivalent calls inferred from this helper
	local thread3 = thread
	if thread3 ~= nil then
		task.cancel(thread3)
		thread = nil
	end
end

local function cancelBuyDismissTimer() -- 1 equivalent call inferred from this helper
	local thread = thread2
	if thread ~= nil then
		task.cancel(thread)
		thread2 = nil
	end
end

local function isChipShowing(p): boolean -- 8 equivalent calls inferred from this helper
	local handle = signal(p)
	if handle == nil then
		return false
	end
	local result = NotificationsOrchestrator.getActiveForSlot(FreeTrialTopBarChip)(p)
	return result ~= nil and result.payload.slot == "FreeTrialTopBarChip" and result.handle == handle
end

local function isPresented(p)
	if isChipShowing(p) then -- inferred equivalent call
		return true
	end
	return fn4(p or false)
end

local function chipImage(p)
	if isChipShowing(p) then -- inferred equivalent call
		local result = NotificationsOrchestrator.getActiveForSlot(FreeTrialTopBarChip)(p)
		if result ~= nil and result.payload.slot == "FreeTrialTopBarChip" then
			return result.payload.image
		end
		return nil
	end
	if FFlagFreeTrialChipBuyAnimation and fn4(p) then
		return fn6(p)
	end
	return nil
end

local function textKey(p): string
	if signal2(p) == "upsell" then
		return "Feature.Catalog.Action.Buy"
	end
	return "Feature.InExperienceShop.Label.Active"
end

local function isEmphasis(p): boolean
	return signal2(p) == "upsell"
end

local function promptsPurchase(player): boolean
	return signal2(player) == "upsell"
end

local function report(p)
	if not isChipShowing(false) then -- inferred equivalent call
		return
	end
	local result = signal(false)
	if result == nil then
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
	NotificationsOrchestrator.report(FreeTrialTopBarChip, result, p)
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

local function dismiss()
	if FFlagFreeTrialChipBuyAnimation then
		fn5(false)
	end
	report({ type = "dismissed", reason = "user" })
end

local function dismissActiveForPurchasedGamePass(gamePassId: string, flag: boolean)
	if not flag or gamePassId2 ~= gamePassId or signal2(false) ~= "active" then
		return
	end

	if v ~= nil and v == count then
		v = nil
		count += 1
		if FFlagFreeTrialChipBuyAnimation then
			fn5(false)
		end
		return
	elseif not isChipShowing(false) then -- inferred equivalent call
		return
	end
	cancelUpsellTimer() -- inferred equivalent call
	if FFlagFreeTrialChipBuyAnimation then
		fn5(false)
	end
	report({ type = "dismissed", reason = "other" })
end

local function buyAutoDismissAfterMs() -- 1 equivalent call inferred from this helper
	if FIntFreeTrialUpsellAutoDismissAfterSecs <= 0 then
		return nil
	end
	return FIntFreeTrialUpsellAutoDismissAfterSecs * 1000
end

local function scheduleBuyAutoDismiss(submit: string) -- 1 equivalent call inferred from this helper
	cancelBuyDismissTimer() -- inferred equivalent call

	if FIntFreeTrialUpsellAutoDismissAfterSecs <= 0 then
		return
	end
	thread2 = task.delay(FIntFreeTrialUpsellAutoDismissAfterSecs, function()
		thread2 = nil
		if signal(false) == submit and isChipShowing(false) then -- inferred equivalent call
			report({ type = "dismissed", reason = "timeout" })
		end
	end)
end

local function submitNotification(kind: string, p)
	if not getInExperienceShopStore(false).getNotificationFreeTrialTopBarChip(false) then
		NotificationsOrchestrator.report(
			FreeTrialTopBarChip,
			kind == "upsell" and "free-trial-top-bar-upsell-chip" or "free-trial-top-bar-chip",
			{ type = "suppressed" }
		)

		return nil
	end
	fn3(kind)
	if kind == "active" then
		gamePassId2 = p.gamePassId
	end
	gamePassId = if kind == "upsell" then p.gamePassId else nil
	local autoDismissAfterMs = if kind == "upsell" then buyAutoDismissAfterMs() else nil -- inferred equivalent call
	local submit = NotificationsOrchestrator.submit({
		slotId = FreeTrialTopBarChip,
		priority = 0,

		enableOnStudio = FFlagTrialNotificationTopBarChipOnStudio,
		lifecycleKey = kind == "upsell" and "free-trial-top-bar-upsell-chip" or "free-trial-top-bar-chip",
		lifecyclePolicy = {
			frequency = {},
			visibility = if autoDismissAfterMs ~= nil then {
				autoDismissAfterMs = autoDismissAfterMs,
			} else nil,
		},

		source = kind == "upsell" and "GamePassFreeTrialUpsellTopBarChip" or "GamePassFreeTrialActiveTopBarChip",
		itemId = p.gamePassId,
		itemType = marketplaceUnifiedItemType.GAME_PASS,
		slotDisplayPayload = {
			slot = "FreeTrialTopBarChip",
			image = if p.image ~= "" then p.image else nil,
		},
	})
	fn2(submit)
	return submit
end

local function submitUpsell(p) -- 1 equivalent call inferred from this helper
	local submit = submitNotification("upsell", p)
	if submit ~= nil then
		scheduleBuyAutoDismiss(submit) -- inferred equivalent call
	end
end

local function promptPurchase()
	report({ type = "activated" })
	local currentGamePassId = gamePassId
	report({ type = "dismissed", reason = "activated" })
	if currentGamePassId == nil or currentGamePassId == "" then
		return
	end

	local initiateShopItemPurchase = require(InExperienceShop.initiateShopItemPurchase)
	initiateShopItemPurchase(
		currentGamePassId,
		"GamePass",
		nil,
		nil,
		if FFlagEnableNotificationsBuyModalSurface then require(parent.PurchasePromptLite).Enums.ProductPurchaseSurface.TopBarChip else nil
	)
end

local function scheduleUpsellTimer(submit: string, p) -- 1 equivalent call inferred from this helper
	cancelUpsellTimer() -- inferred equivalent call
	count += 1
	local thisCount = count
	thread = task.delay(FIntFreeTrialUpsellTimerSecs, function()
		thread = nil
		if thisCount ~= count then
			return
		end
		if signal(false) ~= submit and isChipShowing(false) then -- inferred equivalent call
			return
		end
		if signal(false) == submit and isChipShowing(false) then -- inferred equivalent call
			if FFlagFreeTrialChipBuyAnimation then
				fn7(chipImage(false))
				fn5(true)
			end
			report({ type = "dismissed", reason = "timeout" })
		end
		local result = getInExperienceShopStore(false)
		local function submitBuyUnlessReplaced(flag: boolean) -- 1 equivalent call inferred from this helper
			if thisCount ~= count then
				return
			end
			v = nil
			if flag then
				if FFlagFreeTrialChipBuyAnimation then
					fn5(false)
				end
				return
			end
			submitUpsell(p) -- inferred equivalent call
			if FFlagFreeTrialChipBuyAnimation then
				fn5(false)
			end
		end
		v = thisCount
		result.currentlyOwnsGamePass(p.gamePassId):andThen(submitBuyUnlessReplaced):catch(function()
			submitBuyUnlessReplaced(false) -- inferred equivalent call
		end)
	end)
end

local function start()
	if done then
		return
	end
	done = true

	local lastTrialRedeemThumbnail
	local result = getInExperienceShopStore(false)
	local effect = Signals.createEffect(function(p)
		local trialRedeemThumbnail = result.getTrialRedeemThumbnail(p)
		if trialRedeemThumbnail == nil or trialRedeemThumbnail == lastTrialRedeemThumbnail then
			return
		end
		lastTrialRedeemThumbnail = trialRedeemThumbnail
		if isChipShowing(false) then -- inferred equivalent call
			return
		end
		local v = {
			image = trialRedeemThumbnail.image,
			gamePassId = trialRedeemThumbnail.gamePassId,
		}
		local submit = submitNotification("active", v)
		if submit ~= nil and FIntFreeTrialUpsellTimerSecs > 0 then
			scheduleUpsellTimer(submit, v) -- inferred equivalent call
		end
	end)

	local effect2 = Signals.createEffect(function(p)
		local purchasedOwnedGamePass = result.getPurchasedOwnedGamePass(p)
		if purchasedOwnedGamePass == nil then
			return
		end
		dismissActiveForPurchasedGamePass(purchasedOwnedGamePass.gamePassId, true)
	end)
	fn = function()
		effect()
		effect2()
	end
end

return setmetatable({
	isShowing = isChipShowing,
	isPresented = isPresented,
	handle = signal,
	image = chipImage,
	textKey = textKey,
	isEmphasis = isEmphasis,
	promptsPurchase = promptsPurchase,
	promptPurchase = promptPurchase,
	dismissActiveForPurchasedGamePass = dismissActiveForPurchasedGamePass,
	reportMounted = reportMounted,
	reportViewed = reportViewed,
	reportActivated = reportActivated,
	dismiss = dismiss,
}, {
	__call = function(self)
		start()
		return isChipShowing
	end,
})