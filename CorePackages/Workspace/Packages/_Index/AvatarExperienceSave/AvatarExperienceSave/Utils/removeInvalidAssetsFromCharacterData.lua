local AvatarExperienceSave = script:FindFirstAncestor("AvatarExperienceSave")

local parent = AvatarExperienceSave.Parent
local tutils = require(parent.tutils)

local AvatarSaveContext = require(AvatarExperienceSave.Context.AvatarSaveContext)

local function removeInvalidAssetsFromCharacterData(p, items)
	local flag = false

	for k, item in items do
		if p.equipped.EquippedAssets[item] and p.equipped.EquippedAssets[item][k] then
			flag = true
			p.equipped.EquippedAssets[item][k] = nil

			if tutils.fieldCount(p.equipped.EquippedAssets[item]) == 0 then
				p.equipped.EquippedAssets[item] = nil
			end
		end
	end
	return p, flag
end

return removeInvalidAssetsFromCharacterData