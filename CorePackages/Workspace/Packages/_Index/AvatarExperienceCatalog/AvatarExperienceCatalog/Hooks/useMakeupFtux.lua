local HttpService = game:GetService("HttpService")

local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local SafeAppStorageService = AvatarExperienceCommon.Lib.SafeAppStorageService

local FFlagAXMakeupReleaseFTUX = AvatarExperienceFlags.FFlagAXMakeupReleaseFTUX
local defineFastFlag = game:DefineFastFlag("AXCatalogMakeupFtuxUseMemStorage", false)
local FFlagAXMakeupLayeringTooltipFTUX = AvatarExperienceFlags.FFlagAXMakeupLayeringTooltipFTUX
local FFlagAXSkipMakeupFTUX = AvatarExperienceFlags.FFlagAXSkipMakeupFTUX

local defineFastInt = game:DefineFastInt("AXMakeupLayeringTooltipMaxSeenCount", 2)
local defineFastInt2 = game:DefineFastInt("AXMakeupMax6LayersPromptMaxSeenCount", 3)
local v = if FFlagAXMakeupLayeringTooltipFTUX then false else nil

local function getStorage()
	local item = SafeAppStorageService.getItem("AXCatalogMakeupFTUX", defineFastFlag)
	if not item or item == "" then
		item = "{}"
	end

	local storage = {}
	pcall(function()
		storage = HttpService:JSONDecode(item)
	end)

	return storage
end

local function setStorage(storage) -- 4 equivalent calls inferred from this helper
	pcall(function()
		local json = HttpService:JSONEncode(storage)
		SafeAppStorageService.setItem("AXCatalogMakeupFTUX", json, defineFastFlag)
		SafeAppStorageService.flush()
	end)
end

local function useMakeupFtux()
	local function incrementSeenMakeupMax6LayersPrompt()
		local storage = getStorage()

		if storage.seenMakeupMax6LayersCount == nil then
			storage.seenMakeupMax6LayersCount = 1
		else
			storage.seenMakeupMax6LayersCount = storage.seenMakeupMax6LayersCount + 1
		end
		setStorage(storage) -- inferred equivalent call
	end

	local function shouldShowMakeupMax6LayersPrompt(): boolean
		if FFlagAXSkipMakeupFTUX then
			return false
		end
		local storage = getStorage()

		return not storage.hideMakeupMax6LayersPrompt
			and (storage.seenMakeupMax6LayersCount == nil or storage.seenMakeupMax6LayersCount < defineFastInt2)
	end

	local function hideMakeupMax6LayersPrompt()
		local storage = getStorage()

		storage.hideMakeupMax6LayersPrompt = true
		setStorage(storage) -- inferred equivalent call
	end

	local shouldShowMakeupLayeringTooltip = if FFlagAXMakeupLayeringTooltipFTUX
		then function(): boolean
			if FFlagAXSkipMakeupFTUX then
				return false
			end
			if v then
				return false
			end

			local storage = getStorage()
			local makeupLayeringTooltipSeenCount = storage.makeupLayeringTooltipSeenCount or 0

			return makeupLayeringTooltipSeenCount < defineFastInt
		end
		else nil

	local markMakeupLayeringTooltipSeen = if FFlagAXMakeupLayeringTooltipFTUX
		then function()
			v = true

			local storage = getStorage()
			local makeupLayeringTooltipSeenCount = storage.makeupLayeringTooltipSeenCount or 0
			storage.makeupLayeringTooltipSeenCount = makeupLayeringTooltipSeenCount + 1
			setStorage(storage) -- inferred equivalent call
		end
		else nil

	local shouldShowMakeupReleasePrompt = if FFlagAXMakeupReleaseFTUX
		then function(): boolean
			if FFlagAXSkipMakeupFTUX then
				return false
			end
			local storage = getStorage()

			return not storage.shownMakeupReleasePrompt
		end
		else nil

	local setShownMakeupReleasePrompt = if FFlagAXMakeupReleaseFTUX
		then function()
			local storage = getStorage()

			storage.shownMakeupReleasePrompt = true
			setStorage(storage) -- inferred equivalent call
		end
		else nil

	return {
		shouldShowMakeupMax6LayersPrompt = shouldShowMakeupMax6LayersPrompt,
		hideMakeupMax6LayersPrompt = hideMakeupMax6LayersPrompt,
		shouldShowMakeupLayeringTooltip = shouldShowMakeupLayeringTooltip,
		markMakeupLayeringTooltipSeen = markMakeupLayeringTooltipSeen,
		shouldShowMakeupReleasePrompt = shouldShowMakeupReleasePrompt,
		setShownMakeupReleasePrompt = setShownMakeupReleasePrompt,
		incrementSeenMakeupMax6LayersPrompt = incrementSeenMakeupMax6LayersPrompt,
	}
end

return useMakeupFtux