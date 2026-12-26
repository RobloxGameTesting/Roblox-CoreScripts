local HttpService = game:GetService("HttpService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local SafeAppStorageService = AvatarExperienceCommon.Lib.SafeAppStorageService

local defineFastFlag = game:DefineFastFlag("AXCatalogSaveOptionsUseMemStorage", false)

local function getStorage()
	local item = SafeAppStorageService.getItem("AXCatalogCheckoutPageSaveOptionValues", defineFastFlag)
	if not item or item == "" then
		item = "{}"
	end

	local storage = {}
	pcall(function()
		storage = HttpService:JSONDecode(item)
	end)

	return storage
end

local function setStorage(storage) -- 2 equivalent calls inferred from this helper
	pcall(function()
		local json = HttpService:JSONEncode(storage)
		SafeAppStorageService.setItem("AXCatalogCheckoutPageSaveOptionValues", json, defineFastFlag)
		SafeAppStorageService.flush()
	end)
end

local function useSaveOptionsStoredValues()
	local function getWearAfterPurchase()
		local storage = getStorage()

		if storage.wearAfterPurchase == nil then
			return true
		end
		return storage.wearAfterPurchase
	end

	local function getAddToAvatars()
		local storage = getStorage()
		if storage.addToAvatars == nil then
			return true
		end
		return storage.addToAvatars
	end

	local function setWearAfterPurchase(wearAfterPurchase: boolean)
		local storage = getStorage()
		storage.wearAfterPurchase = wearAfterPurchase
		setStorage(storage) -- inferred equivalent call
	end

	local function setAddToAvatars(addToAvatars: boolean)
		local storage = getStorage()
		storage.addToAvatars = addToAvatars
		setStorage(storage) -- inferred equivalent call
	end

	return {
		setWearAfterPurchase = setWearAfterPurchase,
		getWearAfterPurchase = getWearAfterPurchase,
		setAddToAvatars = setAddToAvatars,
		getAddToAvatars = getAddToAvatars,
	}
end

return useSaveOptionsStoredValues