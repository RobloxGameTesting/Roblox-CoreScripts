local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local Constants = require(AvatarExperienceCatalog.Sdui.Constants)
local normalizeScreenSizeForWire = require(parent.AvatarExperienceCommon).Utils.normalizeScreenSizeForWire

local function getCatalogConfigKey(a: string, b: string): string
	local screenSizeForWire = normalizeScreenSizeForWire(b)
	return `{Constants.CatalogSduiConfigKeyPrefix}-{a}-{screenSizeForWire}`
end

return getCatalogConfigKey