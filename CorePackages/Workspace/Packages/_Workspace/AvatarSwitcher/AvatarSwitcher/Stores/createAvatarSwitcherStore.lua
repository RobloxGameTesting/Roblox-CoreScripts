local AvatarEditorService = game:GetService("AvatarEditorService")
local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed
local Url = require(parent.Http).Url
local Cryo = require(parent.Cryo)
local AvatarExperienceSlotBasedEditor = require(parent.AvatarExperienceSlotBasedEditor)
local InventoryItemAvailability = AvatarExperienceSlotBasedEditor.Enums.InventoryItemAvailability
local AvatarExperienceAnalytics = require(parent.AvatarExperienceAnalytics)
local sendAXCounterV2 = AvatarExperienceAnalytics.sendAXCounterV2

local applyOutfit = require(AvatarSwitcher.Utils.applyOutfit)
local ExperienceAvatarSupportType = require(AvatarSwitcher.Enums.ExperienceAvatarSupportType)
local Constants = require(AvatarSwitcher.Constants)

local FFlagAvatarSwitcherUseAvatarInventoryEndpoint = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherUseAvatarInventoryEndpoint

local FFlagAvatarSwitcherAccurateAvatarWarning = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherAccurateAvatarWarning
local FFlagAvatarSwitcherCounters = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherCounters

local FFlagAvatarSwitcherExpiredItemsWarning = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherExpiredItemsWarning

local FFlagAXInventoryIncludeUnavailableItems = require(parent.AvatarExperienceFlags).FFlagAXInventoryIncludeUnavailableItems
local defineFastFlag = game:DefineFastFlag("AvatarSwitcherPcallApplyOutfit", false)

local types = require(AvatarSwitcher.types)

local text = Url.AVATAR_URL .. "v1/avatar-inventory?"
local text2 = Url.AVATAR_URL .. "v2/avatar/experience/get-experience-avatar-support"

local function createAvatarSwitcherStore()
	local signal, fn = createSignal({})
	local signal2, fn2 = createSignal({})
	local signal3, fn3 = createSignal(false)
	local signal4, fn4 = createSignal(nil)
	local signal5, fn5 = createSignal(false)
	local signal6, fn6 = createSignal(false)

	local signal7, fn7 = createSignal(nil)
	local signal8, fn8 = createSignal(nil)
	local signal9, fn9 = createSignal(nil)

	local computed = createComputed(function(p)
		return signal3(p) and #signal(p) == 0
	end)

	local computed2 = createComputed(function(p)
		local result = signal4(p)
		if result == nil then
			return nil
		end
		local result2 = signal2(p)
		return result2[result]
	end)

	local function toggleRespawnPrompt(enabled: boolean)
		fn5(enabled)
	end

	local function fetchOutfitDetails(key: number)
		local success, result = pcall(function()
			return AvatarEditorService:GetOutfitDetailsAsync(key)
		end)
		if success then
			local list
			if FFlagAvatarSwitcherAccurateAvatarWarning then
				list = {}
				if result.Assets then
					for _, asset in result.Assets do
						table.insert(list, asset.Id)
					end
				end
			end

			local v = {
				id = result.Id,
				name = result.Name,
				rigType = if result.PlayerAvatarType == "R6" then Enum.HumanoidRigType.R6 else Enum.HumanoidRigType.R15,
				assetIds = if FFlagAvatarSwitcherAccurateAvatarWarning then list else nil,
			}
			fn2(function(p)
				return Cryo.Dictionary.join(p, { [key] = v })
			end)
		else
			warn(`Avatar Switcher: failed to fetch outfit details for outfitId {key}.`, result)
		end
	end

	local function selectOutfit(p: number?)
		fn4(p)

		if not FFlagAvatarSwitcherUseAvatarInventoryEndpoint and p ~= nil and computed2(false) == nil then
			fetchOutfitDetails(p)
		end
	end

	local v
	local debounce = false
	local function fetchNextOutfitsPage_DEPRECATED()
		if debounce or signal3(false) then
			return
		end
		debounce = true

		if v then
			if v.IsFinished then
				return
			end
			local success, result = pcall(function()
				v:AdvanceToNextPageAsync()
			end)
			if not success then
				warn("Avatar Switcher: failed to fetch next page of user outfits.", result)
				fn3(true)
			end
		else
			local success, result = pcall(function()
				return AvatarEditorService:GetOutfitsAsync(Enum.OutfitSource.Created, Enum.OutfitType.Avatar)
			end)
			if success then
				v = result
			else
				warn("Avatar Switcher: failed to fetch first page of user outfits.", result)
				fn3(true)
			end
		end

		if v then
			local currentPage = v:GetCurrentPage()
			fn(function(p)
				local clone = table.clone(p)
				for _, v in currentPage do
					table.insert(clone, {
						id = v.Id,
						name = v.Name,
					})
				end
				return clone
			end)
			if v.IsFinished then
				fn3(true)
			end
		end

		debounce = false
	end

	local nextPageToken
	local function fetchNextOutfitsPage()
		if debounce or signal3(false) then
			return
		end
		debounce = true

		local v = {
			pageToken = nextPageToken,
			pageLimit = 25,
			sortOption = "recentAdded",
			["itemCategories[0].itemType"] = "outfit",
			["itemCategories[0].itemSubType"] = 3,
			includeUnavailableItems = if FFlagAXInventoryIncludeUnavailableItems then true else nil,
		}
		local text3 = text .. Url:makeQueryString(v)

		local success, result = pcall(function()
			local asyncFullUrl = HttpRbxApiService:GetAsyncFullUrl(text3)
			return HttpService:JSONDecode(asyncFullUrl)
		end)

		if not success then
			warn("Avatar Switcher: failed to fetch user outfits.", result)
			if FFlagAvatarSwitcherCounters then
				sendAXCounterV2(Constants.Counters.OutfitFetchFailed)
			end
			fn3(true)
			debounce = false
			return
		end

		if result.nextPageToken then
			nextPageToken = result.nextPageToken
		else
			fn3(true)
		end

		local avatarInventoryItems = result.avatarInventoryItems or {}
		local list = {}
		local byItemId = {}
		local humanoidRigType = signal8(false)

		for _, avatarInventoryItem in avatarInventoryItems do
			if avatarInventoryItem.availabilityStatus == InventoryItemAvailability.PartiallyAvailableWithUnavailableSubitems then
				continue
			end

			local rigType
			if avatarInventoryItem.outfitDetail and avatarInventoryItem.outfitDetail.playerAvatarType == "R6" then
				rigType = Enum.HumanoidRigType.R6
			else
				rigType = Enum.HumanoidRigType.R15
			end

			local isR15 = humanoidRigType == Enum.HumanoidRigType.R6 and rigType == Enum.HumanoidRigType.R15
			local v2
			if FFlagAvatarSwitcherExpiredItemsWarning then
				v2 = avatarInventoryItem.availabilityStatus == InventoryItemAvailability.PartiallyAvailableWithExpiredSubitems
			end

			local list2
			if FFlagAvatarSwitcherAccurateAvatarWarning then
				list2 = {}
				if avatarInventoryItem.outfitDetail and avatarInventoryItem.outfitDetail.assets then
					for _, asset in avatarInventoryItem.outfitDetail.assets do
						table.insert(list2, asset.id)
					end
				end
			end

			table.insert(list, {
				id = avatarInventoryItem.itemId,
				name = avatarInventoryItem.itemName,
				hasWarning = if FFlagAvatarSwitcherExpiredItemsWarning then isR15 or v2 else isR15,
			})

			byItemId[avatarInventoryItem.itemId] = {
				id = avatarInventoryItem.itemId,
				name = avatarInventoryItem.itemName,
				rigType = rigType,
				availabilityStatus =
					if FFlagAvatarSwitcherExpiredItemsWarning then avatarInventoryItem.availabilityStatus else nil,
				assetIds = if FFlagAvatarSwitcherAccurateAvatarWarning then list2 else nil,
			}
		end

		fn(function(p)
			return Cryo.List.join(p, list)
		end)
		fn2(function(p)
			return Cryo.Dictionary.join(p, byItemId)
		end)

		debounce = false
	end

	local function switchAvatar()
		local result = computed2(false)
		if not result then
			return
		end

		fn6(true)
		if FFlagAvatarSwitcherCounters then
			sendAXCounterV2(Constants.Counters.SwitchAvatar)
		end

		if defineFastFlag then
			local success, result2 = pcall(function()
				applyOutfit(result.id, result.rigType)
			end)
			if not success then
				sendAXCounterV2(Constants.Counters.ApplyOutfitFailed, { errorMessage = tostring(result2) })
			end
		else
			applyOutfit(result.id, result.rigType)
		end

		fn9(result.name)
		fn6(false)
	end

	local function fetchExperienceAvatarSupportType()
		local success, result = pcall(function()
			local asyncFullUrl = HttpRbxApiService:GetAsyncFullUrl(text2)
			return HttpService:JSONDecode(asyncFullUrl)
		end)

		if success then
			local experienceAvatarSupportType = result.experienceAvatarSupportType
			local support
			if experienceAvatarSupportType == 0 then
				support = ExperienceAvatarSupportType.NoSupport
			elseif experienceAvatarSupportType == 2 then
				support = ExperienceAvatarSupportType.FullSupport
			else
				support = ExperienceAvatarSupportType.UnknownSupport
			end
			fn7(support)

			local experienceAvatarType = result.experienceAvatarType
			local v
			if experienceAvatarType == 1 then
				v = Enum.HumanoidRigType.R6
			elseif experienceAvatarType == 3 then
				v = Enum.HumanoidRigType.R15
			end

			fn8(v)
			if FFlagAvatarSwitcherCounters then
				sendAXCounterV2(Constants.Counters.AvatarSupportTypeFetched, {
					supportType = tostring(experienceAvatarSupportType),
					avatarType = tostring(experienceAvatarType),
				})
			end
		else
			fn7(ExperienceAvatarSupportType.UnknownSupport)
			fn8(nil)
			if FFlagAvatarSwitcherCounters then
				sendAXCounterV2(Constants.Counters.AvatarSupportTypeFetchFailed)
			end
		end
	end

	local function clearPendingAvatarName() -- 1 equivalent call inferred from this helper
		fn9(nil)
	end
	if Players.LocalPlayer then
		Players.LocalPlayer.CharacterAdded:Connect(function()
			clearPendingAvatarName() -- inferred equivalent call
		end)
	end

	return {
		getOutfits = signal,
		getLastPageReached = signal3,
		getSelectedOutfitId = signal4,
		getSelectedOutfitDetails = computed2,
		getRespawnPromptShown = signal5,
		getIsSwitching = signal6,
		getIsEmpty = computed,
		getExperienceAvatarSupportType = signal7,
		getExperienceAvatarType = signal8,
		getPendingAvatarName = signal9,
		toggleRespawnPrompt = toggleRespawnPrompt,
		selectOutfit = selectOutfit,
		fetchNextOutfitsPage = if FFlagAvatarSwitcherUseAvatarInventoryEndpoint
			then fetchNextOutfitsPage
			else fetchNextOutfitsPage_DEPRECATED,

		switchAvatar = switchAvatar,
		fetchExperienceAvatarSupportType = fetchExperienceAvatarSupportType,
		clearPendingAvatarName = clearPendingAvatarName,
	}
end

return createAvatarSwitcherStore