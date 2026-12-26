local HttpRbxApiService = game:GetService("HttpRbxApiService")
local HttpService = game:GetService("HttpService")

local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local DataHydration = require(parent.DataHydration)
local Signals = require(parent.Signals)
local Url = require(parent.Http).Url

local AvatarAssetTypeMappings = require(AvatarWorkshop.Constants.AvatarAssetTypeMappings)
local ExperienceAvatarSupportType = require(AvatarWorkshop.Enums.ExperienceAvatarSupportType)

local createSignal = Signals.createSignal
local DataStatus = DataHydration.DataStatus

local text = Url.AVATAR_URL .. "v2/avatar/experience/get-experience-avatar-support"

local supports = {
	[0] = ExperienceAvatarSupportType.NoSupport,
	[2] = ExperienceAvatarSupportType.FullSupport,
}

local forcedRigTypes = {
	[1] = Enum.HumanoidRigType.R6,
	[3] = Enum.HumanoidRigType.R15,
}

local v = {
	supportType = ExperienceAvatarSupportType.UnknownSupport,
	forcedRigType = nil,
}

local function readUnobservedAssetTypes(unobservedItemTypes)
	if type(unobservedItemTypes) ~= "table" then
		return nil
	end

	local result = {}
	for _, unobservedItemType in unobservedItemTypes do
		if type(unobservedItemType) == "table" then
			local itemTypeId = unobservedItemType.itemTypeId
			if unobservedItemType.itemType == "Asset" and type(itemTypeId) == "number" then
				local entry = AvatarAssetTypeMappings.assetTypeFromId[itemTypeId]
				if entry then
					table.insert(result, entry)
				end
			end
		end
	end
	return result
end

local function readBoolean(observed) -- 2 equivalent calls inferred from this helper
	return if type(observed) == "boolean" then observed else nil
end

local function defaultGetAsyncFullUrl(p: string)
	return HttpRbxApiService:GetAsyncFullUrl(p)
end

local function createExperienceAvatarSupportStore(callback)
	local fn = callback or defaultGetAsyncFullUrl
	local signal, fn2 = createSignal(nil)
	local signal2, fn3 = createSignal(DataStatus.NotReady)
	local support = {
		data = signal,
		status = signal2,
	}

	local done = false

	local function fetch()
		if done then
			return
		end
		done = true

		task.spawn(function()
			local success, result = pcall(function()
				return HttpService:JSONDecode(fn(text))
			end)

			if success and type(result) == "table" then
				fn2({
					supportType = supports[result.experienceAvatarSupportType]
						or ExperienceAvatarSupportType.UnknownSupport,
					forcedRigType = forcedRigTypes[result.experienceAvatarType],
					unobservedAssetTypes = readUnobservedAssetTypes(result.unobservedItemTypes),
					isLayeredClothingObserved = readBoolean(result.isLayeredClothingObserved), -- inferred equivalent call
					isFacialAnimationObserved = readBoolean(result.isFacialAnimationObserved), -- inferred equivalent call
				})
				fn3(DataStatus.Ready)
			else
				warn("AvatarWorkshop: couldn't load the experience's avatar support:", result)
				fn2(v)
				fn3(DataStatus.Failed)
			end
		end)
	end

	return {
		getSupport = function()
			return support
		end,
		fetch = fetch,
	}
end

return createExperienceAvatarSupportStore