local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local RunService = game:GetService("RunService")
local AvatarExperienceModel = require(parent.AvatarExperienceModel)
local ItemLicenseType = AvatarExperienceModel.Enums.ItemLicenseType
local normalize = require(script.Parent.normalize)
local getRawItemLicensingInfo = require(script.Parent.getRawItemLicensingInfo)

local FFlagAXMarketplaceLicensingItemDetails = require(parent.AvatarExperienceFlags).FFlagAXMarketplaceLicensingItemDetails

local parties = { ItemLicenseType.FirstParty, ItemLicenseType.ThirdParty }

local normalizeTableFn = normalize.makeNormalizeTableFn({
	id = { fn = normalize.normalizeString },
	licenseType = normalize.makeRequired(normalize.makeNormalizeValueFn(parties)),
	badgeAssetId = { fn = normalize.normalizeString },
	name = { fn = normalize.normalizeString },
	licenseHolder = { fn = normalize.normalizeString },
	licenseDisplayName = if FFlagAXMarketplaceLicensingItemDetails then { fn = normalize.normalizeString } else nil,
})

return function(p)
	local rawItemLicensingInfo = getRawItemLicensingInfo(p) or p

	local licenseType = if type(rawItemLicensingInfo) == "table" then rawItemLicensingInfo.licenseType else nil
	if RunService:IsStudio() and licenseType ~= nil and table.find(parties, licenseType) == nil then
		warn(`Unsupported item licensing type: {tostring(licenseType)}`)
	end

	local tableFn = normalizeTableFn(rawItemLicensingInfo)
	return tableFn
end