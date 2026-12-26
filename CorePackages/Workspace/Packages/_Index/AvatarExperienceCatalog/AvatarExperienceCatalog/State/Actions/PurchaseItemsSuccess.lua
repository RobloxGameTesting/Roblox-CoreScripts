local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent
local Rodux = require(parent.Rodux)

local createAXShoppingCartStore = require(AvatarExperienceCatalog.Stores.createAXShoppingCartStore)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXMISSaveWearFix = AvatarExperienceFlags.FFlagAXMISSaveWearFix

return Rodux.makeActionCreator(script.Name, function(data)
	return {
		equippableAssets = data.equippableAssets,
		items = data.items,
		replaceAllEquippedAssets = data.replaceAllEquippedAssets,
		shouldClearEquippedMakeup = data.shouldClearEquippedMakeup,
		bodyColor3s = data.bodyColor3s,
		bodyScales = data.bodyScales,
		bodyPartColorRangeIds = data.bodyPartColorRangeIds,
		makeupAssetsOnHumanoid = if FFlagAXMISSaveWearFix then data.makeupAssetsOnHumanoid else nil,
	}
end)