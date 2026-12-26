local Players = game:GetService("Players")

local parent = script.Parent
local parent2 = parent.Parent

local UserProfiles = require(parent2.UserProfiles)

local FFlagUserProfilePlatformProfile = require(parent2.SharedFlags).FFlagUserProfilePlatformProfile

local _, result = pcall(function()
	return game:GetService("PlatformFriendsService")
end)

local UserProfileStore = UserProfiles.Stores.UserProfileStore

local function getInExperienceCombinedName(keys)
	local namesByUserIds = UserProfileStore.get().fetchNamesByUserIds(keys)
	local data = namesByUserIds(false).data

	local getInExperienceCombinedNames = {}
	for k, v in data do
		local key = keys[k]
		getInExperienceCombinedNames[key] = v.names.getInExperienceCombinedName
	end

	return getInExperienceCombinedNames
end

local function getPlatformData(keys)
	local namesByUserIds = UserProfileStore.get().fetchNamesByUserIds(keys, nil, FFlagUserProfilePlatformProfile)
	local data = namesByUserIds(false).data

	local platformData = {}
	for k, v in data do
		local key = keys[k]
		platformData[key] = {
			platformName = v.names.getPlatformName,
			platformProfileId = v.getPlatformProfileId,
		}
	end

	return platformData
end

local function canShowPlatformProfile(kind: string) -- 1 equivalent call inferred from this helper
	return game:GetEngineFeature("PlatformFriendsService")
		and game:GetEngineFeature("PlatformFriendsProfile")
		and result
		and result:IsProfileEnabled()
		and kind
		and kind ~= ""
end

local function showPlatformProfile(p: string)
	if canShowPlatformProfile(p) then -- inferred equivalent call
		result:ShowProfile(p)
	end
end

local function comparePeople(a, b): boolean
	local localPlayer = Players.LocalPlayer

	local name = a.Name:lower()
	local name2 = b.Name:lower()

	if a == localPlayer then
		name = " "
	end
	if b == localPlayer then
		name2 = " "
	end

	return name < name2
end

local function sortPeople(list)
	table.sort(list, comparePeople)
	return list
end

local function showPersonButtons(player, p: number?): boolean
	local localPlayer = Players.LocalPlayer
	return player ~= nil and localPlayer ~= nil and player ~= localPlayer and p > 0 and localPlayer.UserId > 0
end

return {
	getInExperienceCombinedName = getInExperienceCombinedName,
	getPlatformData = getPlatformData,
	canShowPlatformProfile = canShowPlatformProfile,
	showPlatformProfile = showPlatformProfile,
	comparePeople = comparePeople,
	sortPeople = sortPeople,
	showPersonButtons = showPersonButtons,
}