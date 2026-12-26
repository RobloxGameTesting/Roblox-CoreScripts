local UGCValidationService = game:GetService("UGCValidationService")

local parent = script.Parent.Parent

local util = parent.util
local ParseContentIds = require(util.ParseContentIds)

local flags = parent.flags
local getFFlagUGCValidateEmptySurfaceAppearance = require(flags.getFFlagUGCValidateEmptySurfaceAppearance)

local TexturePackUtils = {}

local function findSurfaceAppearances(descendant, flag: boolean)
	local surfaceAppearances = {}
	local surfaceAppearances2 = {}

	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	for _, surfaceAppearance in descendants do
		if not surfaceAppearance:IsA("SurfaceAppearance") then
			continue
		end

		local propertyValue = UGCValidationService:GetPropertyValue(surfaceAppearance, "TexturePack")
		local assetId = if propertyValue then ParseContentIds.tryGetAssetIdFromContentId(propertyValue) else nil

		if assetId then
			table.insert(surfaceAppearances, surfaceAppearance)
		elseif getFFlagUGCValidateEmptySurfaceAppearance() then
			local v = surfaceAppearance.ColorMap and surfaceAppearance.ColorMap ~= ""
				or surfaceAppearance.MetalnessMap and surfaceAppearance.MetalnessMap ~= ""
				or surfaceAppearance.NormalMap and surfaceAppearance.NormalMap ~= ""
				or surfaceAppearance.RoughnessMap and surfaceAppearance.RoughnessMap ~= ""
				or surfaceAppearance.EmissiveMaskContent
					and surfaceAppearance.EmissiveMaskContent.SourceType == Enum.ContentSourceType.Uri
					and surfaceAppearance.EmissiveMaskContent.Uri
					and surfaceAppearance.EmissiveMaskContent.Uri ~= ""

			if v or not flag then
				table.insert(surfaceAppearances2, surfaceAppearance)
			end
		else
			table.insert(surfaceAppearances2, surfaceAppearance)
		end
	end

	return surfaceAppearances, surfaceAppearances2
end

function TexturePackUtils.findSurfaceAppearancesMissingTexturePacks(instance, flag: boolean)
	local _, surfaceAppearancesMissingTexturePacks = findSurfaceAppearances(instance, flag)
	return surfaceAppearancesMissingTexturePacks
end

function TexturePackUtils.findSurfaceAppearancesWithTexturePacks(instance)
	local surfaceAppearances = findSurfaceAppearances(instance, false)
	return surfaceAppearances
end

return TexturePackUtils