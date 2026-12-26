local parent = script.Parent

local GetDeprecatedIconImageSetData = require(parent.Deprecated.GetDeprecatedIconImageSetData)
local StaticFallbackImages = require(parent.Deprecated.StaticFallbackImages)

local getResolutionScale = require(parent.getResolutionScale)

local resolutionScale = getResolutionScale()
local deprecatedIconImageSetData = GetDeprecatedIconImageSetData(resolutionScale)

local parent2 = parent.Parent
local BuilderIcons = require(parent2.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox
local whitelistedIconAssets = require(parent.whitelistedIconAssets)

local DeprecatedIconImages = {}

for k, v in deprecatedIconImageSetData do
	if uiblox[k] and whitelistedIconAssets[k] == nil then
		local deprecatedIconImage = {}

		for k2, v2 in v do
			if k2 == "ImageSet" then
				deprecatedIconImage.Image = StaticFallbackImages[v2]
			else
				deprecatedIconImage[k2] = v2
			end
		end
		DeprecatedIconImages[k] = deprecatedIconImage
	end
end

return DeprecatedIconImages