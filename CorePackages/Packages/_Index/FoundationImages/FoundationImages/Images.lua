local parent = script.Parent
local GetImageSetData = require(parent.Generated.GetImageSetData)
local FallbackImages = require(parent.Generated.FallbackImages)

local ImagesTypes = require(parent.ImagesTypes)
local getResolutionScale = require(parent.getResolutionScale)

local CorePackages = game:GetService("CorePackages")
local resolutionScale = getResolutionScale()

local imageSetData, v = GetImageSetData(resolutionScale)

local parent2 = parent.Parent
local BuilderIcons = require(parent2.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox
local whitelistedIconAssets = require(parent.whitelistedIconAssets)

local function getStaticLuaAppsPackageDir(): string? -- 1 equivalent call inferred from this helper
	if CorePackages == nil then
		return nil
	end

	return "LuaPackages/Packages/_Index/FoundationImages/FoundationImages"
end

local function getImagePath(staticLuaAppsPackageDir: string?, key: string) -- 1 equivalent call inferred from this helper
	if staticLuaAppsPackageDir == nil then
		return FallbackImages[key]
	end
	return string.format("rbxasset://%s/SpriteSheets/%s.png", staticLuaAppsPackageDir, key)
end

local staticLuaAppsPackageDir = getStaticLuaAppsPackageDir() -- inferred equivalent call

local Images = {}

for k, value in imageSetData do
	if whitelistedIconAssets[k] == nil and uiblox[k] then
		continue
	end

	assert(typeof(value) == "table", "invalid sourceData from GetImageSetData for scale " .. tostring(v))
	local image = {}
	for k2, v2 in value do
		if k2 == "ImageSet" then
			image.Image = getImagePath(staticLuaAppsPackageDir, v2) -- inferred equivalent call
		else
			image[k2] = v2
		end
	end
	Images[k] = image
end

setmetatable(Images, {
	__index = function(self, key)
		local entry = uiblox[key]
		if entry then
			local v = { ImageRectOffset = Vector2.new(0, 0), ImageRectSize = Vector2.new(0, 0), Image = key }
			self[key] = v
			return v
		end

		error(("%q is not a valid member of Images"):format(tostring(key)), 2)
	end,
})

return Images