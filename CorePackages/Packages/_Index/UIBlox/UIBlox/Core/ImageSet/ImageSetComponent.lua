local createImageSetComponent = require(script.Parent.createImageSetComponent)

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local Images = require(parent3.App.ImageSet.Images)

local ImagesResolutionScale = Images.ImagesResolutionScale

return {
	Button = createImageSetComponent("ImageButton", ImagesResolutionScale),
	Label = createImageSetComponent("ImageLabel", ImagesResolutionScale),
}