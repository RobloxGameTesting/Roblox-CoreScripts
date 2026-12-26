local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local SafeAppStorageService = AvatarExperienceCommon.Lib.SafeAppStorageService
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXCatalogOffersDismissedStorageKeyFix = AvatarExperienceFlags.FFlagAXCatalogOffersDismissedStorageKeyFix
local MarketplaceOffersBannerTypes = require(AvatarExperienceCatalog.Api.GetMarketplaceOffersBanner.MarketplaceOffersBannerTypes)
local marketplaceOffersBannerDisplay = require(AvatarExperienceCatalog.Api.GetMarketplaceOffersBanner.marketplaceOffersBannerDisplay)
local getLocalUserId = require(script.Parent.getLocalUserId)

local getMarketplaceOffersBannerOfferDisplayId = marketplaceOffersBannerDisplay.getMarketplaceOffersBannerOfferDisplayId
local getMarketplaceOffersBannerOfferDisplayTitle = marketplaceOffersBannerDisplay.getMarketplaceOffersBannerOfferDisplayTitle
local text = FFlagAXCatalogOffersDismissedStorageKeyFix and "AXCatalogOffersDismissed"
	or "AXCatalogOffersBannerDismissed"
local defineFastFlag = game:DefineFastFlag("AXCatalogOffersBannerAppStorageUseMemStorage", false)

local function normalizeOfferId(value: string?): string -- 5 equivalent calls inferred from this helper
	return value or ""
end

local function offerIdMapContains(byOfferId, offerId: string): boolean -- 3 equivalent calls inferred from this helper
	return byOfferId[offerId] == true
end

local function coerceDecodedToOfferIdMapStorage(items)
	if typeof(items) ~= "table" then
		return nil
	end
	local sets = {}
	local flag = false
	for k, item in items do
		if typeof(k) == "string" and typeof(item) == "table" then
			local sets2 = {}
			for k2, v in item do
				if typeof(k2) == "string" and v == true then
					sets2[k2] = true
				end
			end
			sets[k] = sets2
			flag = true
		end
	end
	if not flag then
		return nil
	end
	return sets
end

local function readStorageRecord(p: string, callback)
	local item = SafeAppStorageService.getItem(p, defineFastFlag)
	if not item or item == "" then
		return nil
	end
	local success, result = pcall(function()
		return HttpService:JSONDecode(item)
	end)
	if not success then
		return nil
	end
	return callback(result)
end

local function readDismissStorage() -- 2 equivalent calls inferred from this helper
	return readStorageRecord(text, coerceDecodedToOfferIdMapStorage)
end

local function readSheetFtuxStorage() -- 2 equivalent calls inferred from this helper
	return readStorageRecord("AXCatalogOffersSheetFTUX", coerceDecodedToOfferIdMapStorage)
end

local function dismissRecordMatchesPayload(byUserId, p)
	local offerId = normalizeOfferId(p.offerId) -- inferred equivalent call
	return byUserId[p.userId] ~= nil and offerIdMapContains(byUserId[p.userId], offerId) -- inferred equivalent call
end

local function resolveVisibleOffer(p)
	local localUserId = getLocalUserId(Players)

	local v = {}
	if localUserId ~= nil then
		local dismissStorage = readDismissStorage() -- inferred equivalent call
		if dismissStorage and dismissStorage[localUserId] then
			v = dismissStorage[localUserId]
		end
	end

	for _, offer in p.offers do
		local marketplaceOffersBannerOfferDisplayTitle = getMarketplaceOffersBannerOfferDisplayTitle(offer)
		if marketplaceOffersBannerOfferDisplayTitle and marketplaceOffersBannerOfferDisplayTitle ~= "" then
			local offerId = normalizeOfferId(getMarketplaceOffersBannerOfferDisplayId(offer)) -- inferred equivalent call
			if localUserId == nil or not offerIdMapContains(v, offerId) then -- inferred equivalent call
				return offer
			end
		end
	end

	return nil
end

local function shouldHydrateDismissed(p): boolean
	if getLocalUserId(Players) == nil then
		return false
	end
	return resolveVisibleOffer(p) == nil
end

local function writeDismissedForCurrentOffer(value: string?)
	local localUserId = getLocalUserId(Players)
	if localUserId == nil then
		return
	end
	local offerId = normalizeOfferId(value) -- inferred equivalent call

	local dismissStorage = readDismissStorage() or {} -- inferred equivalent call
	local v = dismissStorage[localUserId]
	if v == nil then
		v = {}
		dismissStorage[localUserId] = v
	end
	v[offerId] = true
	pcall(function()
		local json = HttpService:JSONEncode(dismissStorage)
		SafeAppStorageService.setItem(text, json, defineFastFlag)
		SafeAppStorageService.flush()
	end)
end

local function shouldAutoOpenOfferSheetForCurrentOffer(value: string?): boolean
	local localUserId = getLocalUserId(Players)
	if localUserId == nil then
		return false
	end
	local sheetFtuxStorage = readSheetFtuxStorage() -- inferred equivalent call
	if sheetFtuxStorage == nil or sheetFtuxStorage[localUserId] == nil then
		return true
	end
	return not offerIdMapContains(sheetFtuxStorage[localUserId], normalizeOfferId(value)) -- inferred equivalent call
end

local function writeSeenOfferSheetForCurrentOffer(value: string?)
	local localUserId = getLocalUserId(Players)
	if localUserId == nil then
		return
	end
	local offerId = normalizeOfferId(value) -- inferred equivalent call

	local sheetFtuxStorage = readSheetFtuxStorage() or {} -- inferred equivalent call
	local v = sheetFtuxStorage[localUserId]
	if v == nil then
		v = {}
		sheetFtuxStorage[localUserId] = v
	end
	v[offerId] = true
	pcall(function()
		local json = HttpService:JSONEncode(sheetFtuxStorage)
		SafeAppStorageService.setItem(
			"AXCatalogOffersSheetFTUX",
			json,
			defineFastFlag
		)
		SafeAppStorageService.flush()
	end)
end

return {
	STORAGE_KEY = text,
	SHEET_FTUX_STORAGE_KEY = "AXCatalogOffersSheetFTUX",
	readDismissStorage = readDismissStorage,
	readSheetFtuxStorage = readSheetFtuxStorage,
	dismissRecordMatchesPayload = dismissRecordMatchesPayload,
	dismissedOfferIdsContains = offerIdMapContains,
	normalizeOfferIdForStorage = normalizeOfferId,
	resolveVisibleOffer = resolveVisibleOffer,
	shouldHydrateDismissed = shouldHydrateDismissed,
	shouldAutoOpenOfferSheetForCurrentOffer = shouldAutoOpenOfferSheetForCurrentOffer,
	writeDismissedForCurrentOffer = writeDismissedForCurrentOffer,
	writeSeenOfferSheetForCurrentOffer = writeSeenOfferSheetForCurrentOffer,
}