local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")
local parent = AvatarExperienceSave.Parent

local tutils = require(parent.tutils)

local AvatarSaveContext = require(AvatarExperienceSave.Context.AvatarSaveContext)
local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXBackgroundsPersistence = AvatarExperienceFlags.FFlagAXBackgroundsPersistence

local function filterEmptyDicts(p)
	local clone = table.clone(p)
	for k, v in clone do
		if type(v) == "table" and next(v) == nil then
			clone[k] = nil
		end
	end
	return clone
end

local function deepEqualWithoutEmptyDicts(a, b) -- 4 equivalent calls inferred from this helper
	local filteredEmptyDicts = filterEmptyDicts(a)
	local filteredEmptyDicts2 = filterEmptyDicts(b)
	return tutils.deepEqual(filteredEmptyDicts, filteredEmptyDicts2)
end

local function getSaveDict(a, b)
	local equipped = a.equipped
	local equipped2 = b.equipped

	local background
	if FFlagAXBackgroundsPersistence then
		background = equipped.BackgroundAssetId ~= equipped2.BackgroundAssetId
	end

	return {
		BodyColors = not deepEqualWithoutEmptyDicts(equipped.BodyColor3s, equipped2.BodyColor3s), -- inferred equivalent call
		AvatarType = equipped.AvatarType ~= equipped2.AvatarType,
		Scales = not deepEqualWithoutEmptyDicts(equipped.AvatarScales, equipped2.AvatarScales), -- inferred equivalent call
		Assets = equipped.EquippedAssets
			and not deepEqualWithoutEmptyDicts(equipped.EquippedAssets, equipped2.EquippedAssets), -- inferred equivalent call
		Emotes = not deepEqualWithoutEmptyDicts(equipped.EquippedEmotes.slotInfo, equipped2.EquippedEmotes.slotInfo), -- inferred equivalent call

		Background = background,
	}
end

return getSaveDict