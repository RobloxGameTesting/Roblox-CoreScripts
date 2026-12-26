local HttpService = game:GetService("HttpService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)

local SafeAppStorageService = AvatarExperienceCommon.Lib.SafeAppStorageService

local defineFastFlag = game:DefineFastFlag("AXTimedOptionsFtuxUseMemStorage", false)
local defineFastFlag2 = game:DefineFastFlag("AXDisableTimedOptionsFtux", false)

local function getStorage()
	local item = SafeAppStorageService.getItem("AXSlotBasedEditorCustomizeFtux", defineFastFlag)
	if not item or item == "" then
		item = "{}"
	end

	local storage = {}
	pcall(function()
		storage = HttpService:JSONDecode(item)
	end)

	return storage
end

local function setStorage(storage) -- 3 equivalent calls inferred from this helper
	pcall(function()
		local json = HttpService:JSONEncode(storage)
		SafeAppStorageService.setItem("AXSlotBasedEditorCustomizeFtux", json, defineFastFlag)
		SafeAppStorageService.flush()
	end)
end

local function useTimedOptionsFtux()
	local function shouldShow2OptionToolTipOnBuyActionBar(): boolean
		if defineFastFlag2 then
			return false
		end

		local storage = getStorage()

		return not storage.hide2OptionToolTipOnBuyActionBar
	end

	local function hide2OptionToolTipOnBuyActionBar()
		local storage = getStorage()

		storage.hide2OptionToolTipOnBuyActionBar = true
		setStorage(storage) -- inferred equivalent call
	end

	local function shouldShow2OptionToolTipInCheckoutPage(): boolean
		if defineFastFlag2 then
			return false
		end

		local storage = getStorage()

		return not storage.hide2OptionToolTipInCheckoutPage
	end

	local function hide2OptionToolTipInCheckoutPage()
		local storage = getStorage()

		storage.hide2OptionToolTipInCheckoutPage = true
		setStorage(storage) -- inferred equivalent call
	end

	local function shouldShow2OptionOfferPillTooltip(): boolean
		if defineFastFlag2 then
			return false
		end

		local storage = getStorage()

		return not storage.hide2OptionOfferPillTooltip
	end

	local function hide2OptionOfferPillTooltip()
		local storage = getStorage()

		storage.hide2OptionOfferPillTooltip = true
		setStorage(storage) -- inferred equivalent call
	end

	return {
		shouldShow2OptionToolTipOnBuyActionBar = shouldShow2OptionToolTipOnBuyActionBar,
		hide2OptionToolTipOnBuyActionBar = hide2OptionToolTipOnBuyActionBar,
		shouldShow2OptionToolTipInCheckoutPage = shouldShow2OptionToolTipInCheckoutPage,
		hide2OptionToolTipInCheckoutPage = hide2OptionToolTipInCheckoutPage,
		shouldShow2OptionOfferPillTooltip = shouldShow2OptionOfferPillTooltip,
		hide2OptionOfferPillTooltip = hide2OptionOfferPillTooltip,
	}
end

return useTimedOptionsFtux