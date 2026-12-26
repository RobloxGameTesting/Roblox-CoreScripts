local GetImageSetData = require(script.Parent.GetImageSetData)
local GetImageSetPathPattern = require(script.Parent.GetImageSetPathPattern)
local Images = require(script.Parent.Parent.FoundationImages).Images

local types = require(script.Parent.types)

local function GetImageData(key: string, p: number?)
	local imageSetData = GetImageSetData(p or Images.ImagesResolutionScale)
	local entry = imageSetData[key]

	if entry == nil then
		return nil
	end
	return {
		Image = GetImageSetPathPattern(entry.ImageSet),
		ImageRectSize = entry.ImageRectSize,
		ImageRectOffset = entry.ImageRectOffset,
	}
end

return GetImageData