local parent = script.Parent
local parent2 = parent.Parent.Parent
local FoundationImages = require(parent2.Parent.FoundationImages)

local Images = FoundationImages.Images

Images.ImagesResolutionScale = FoundationImages.getResolutionScale()

return FoundationImages.Images