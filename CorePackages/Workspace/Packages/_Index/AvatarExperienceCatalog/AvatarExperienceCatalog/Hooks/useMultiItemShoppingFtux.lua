local HttpService = game:GetService("HttpService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local SafeAppStorageService = AvatarExperienceCommon.Lib.SafeAppStorageService

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXDisableMultiItemShoppingFtux = AvatarExperienceFlags.FFlagAXDisableMultiItemShoppingFtux

local defineFastFlag = game:DefineFastFlag("AXCatalogMultiItemShoppingFtuxUseMemStorage", false)

local defineFastInt = game:DefineFastInt("AXCatalogMultiItemShoppingFtuxOtherPromptMaxCount", 3)

local function getStorage()
	local item = SafeAppStorageService.getItem("AXCatalogMultiItemShoppingFTUX", defineFastFlag)
	if not item or item == "" then
		item = "{}"
	end

	local storage = {}
	pcall(function()
		storage = HttpService:JSONDecode(item)
	end)

	return storage
end

local function setStorage(storage) -- 6 equivalent calls inferred from this helper
	pcall(function()
		local json = HttpService:JSONEncode(storage)
		SafeAppStorageService.setItem(
			"AXCatalogMultiItemShoppingFTUX",
			json,
			defineFastFlag
		)
		SafeAppStorageService.flush()
	end)
end

local function useMultiItemShoppingFtux()
	local function shouldShowTooltipOnCheckoutButton(): boolean
		if FFlagAXDisableMultiItemShoppingFtux then
			return false
		end
		local storage = getStorage()

		return not storage.seenTooltipOnCheckoutButton
	end

	local function shouldShowClearAllItemsPrompt(): boolean
		if FFlagAXDisableMultiItemShoppingFtux then
			return false
		end
		local storage = getStorage()

		return not storage.hideClearAllItemsPrompt
			and (storage.clearAllItemsPromptCount == nil or storage.clearAllItemsPromptCount < defineFastInt)
	end

	local function shouldShowWearAvatarReplaceAllItemsPrompt(): boolean
		if FFlagAXDisableMultiItemShoppingFtux then
			return false
		end
		local storage = getStorage()

		return not storage.hideWearAvatarReplaceAllItemsPrompt
			and (
				storage.wearAvatarReplaceAllItemsPromptCount == nil
				or storage.wearAvatarReplaceAllItemsPromptCount < defineFastInt
			)
	end

	local function shouldShowItemReplacedOnAvatarPrompt(): boolean
		if FFlagAXDisableMultiItemShoppingFtux then
			return false
		end
		local storage = getStorage()

		return not storage.seenItemReplacedOnAvatarPrompt
	end

	local function setSeenTooltipOnCheckoutButton()
		local storage = getStorage()

		storage.seenTooltipOnCheckoutButton = true
		setStorage(storage) -- inferred equivalent call
	end

	local function hideClearAllItemsPrompt()
		local storage = getStorage()

		storage.hideClearAllItemsPrompt = true
		setStorage(storage) -- inferred equivalent call
	end

	local function incrementClearAllItemsPromptCount()
		local storage = getStorage()

		if storage.clearAllItemsPromptCount == nil then
			storage.clearAllItemsPromptCount = 1
		else
			storage.clearAllItemsPromptCount = storage.clearAllItemsPromptCount + 1
		end
		setStorage(storage) -- inferred equivalent call
	end

	local function hideWearAvatarReplaceAllItemsPrompt()
		local storage = getStorage()

		storage.hideWearAvatarReplaceAllItemsPrompt = true
		setStorage(storage) -- inferred equivalent call
	end

	local function incrementWearAvatarReplaceAllItemsPromptCount()
		local storage = getStorage()

		if storage.wearAvatarReplaceAllItemsPromptCount == nil then
			storage.wearAvatarReplaceAllItemsPromptCount = 1
		else
			storage.wearAvatarReplaceAllItemsPromptCount = storage.wearAvatarReplaceAllItemsPromptCount + 1
		end
		setStorage(storage) -- inferred equivalent call
	end

	local function setSeenItemReplaceOnAvatarPrompt()
		local storage = getStorage()

		storage.seenItemReplacedOnAvatarPrompt = true
		setStorage(storage) -- inferred equivalent call
	end

	return {
		shouldShowTooltipOnCheckoutButton = shouldShowTooltipOnCheckoutButton,
		shouldShowClearAllItemsPrompt = shouldShowClearAllItemsPrompt,
		shouldShowWearAvatarReplaceAllItemsPrompt = shouldShowWearAvatarReplaceAllItemsPrompt,
		setSeenTooltipOnCheckoutButton = setSeenTooltipOnCheckoutButton,
		hideClearAllItemsPrompt = hideClearAllItemsPrompt,
		incrementClearAllItemsPromptCount = incrementClearAllItemsPromptCount,
		hideWearAvatarReplaceAllItemsPrompt = hideWearAvatarReplaceAllItemsPrompt,
		incrementWearAvatarReplaceAllItemsPromptCount = incrementWearAvatarReplaceAllItemsPromptCount,
		shouldShowItemReplacedOnAvatarPrompt = shouldShowItemReplacedOnAvatarPrompt,
		setSeenItemReplaceOnAvatarPrompt = setSeenItemReplaceOnAvatarPrompt,
	}
end

return useMultiItemShoppingFtux