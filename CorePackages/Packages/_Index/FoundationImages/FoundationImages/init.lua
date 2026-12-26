local Flags = require(script.Flags)
local ImagesTypes = require(script.ImagesTypes)

local FoundationImages = {
	getResolutionScale = require(script.getResolutionScale),
	Images = require(script.Images),

	IconImages_DEPRECATED =
		if Flags.FoundationImagesLazyDeprecatedIcons then nil else require(script.DeprecatedIconImages),
	Flags = Flags,
}

if Flags.FoundationImagesLazyDeprecatedIcons then
	setmetatable(FoundationImages, {
		__index = function(self, key)
			if key ~= "IconImages_DEPRECATED" then
				return nil
			end
			local DeprecatedIconImages = require(script.DeprecatedIconImages)
			rawset(self, key, DeprecatedIconImages)
			return DeprecatedIconImages
		end,
	})
end

return FoundationImages