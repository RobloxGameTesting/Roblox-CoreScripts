local CorePackages = game:GetService("CorePackages")
local ArgCheck = require(CorePackages.Workspace.Packages.ArgCheck)

local GetImageSetData = require(script.Parent.GetImageSetData)

local GuiService = game:GetService("GuiService")

local resolutionScale = GuiService:GetResolutionScale()
local imageSetData = GetImageSetData(resolutionScale)

local Images = {}
for k, v in pairs(imageSetData) do
	ArgCheck.isType(v, "table", "value")
	local image = {}
	for k2, v2 in pairs(v) do
		if k2 == "ImageSet" then
			image.Image = string.format("rbxasset://textures/ui/ImageSet/%s.png", v2)
		else
			image[k2] = v2
		end
	end
	Images[k] = image
end

setmetatable(Images, {
	__index = function(self, key)
		error(("%q is not a valid member of Images"):format(tostring(key)), 2)
	end,
})

return Images