local GuiService = game:GetService("GuiService")

local success, resolutionScale = pcall(GuiService.GetResolutionScale, GuiService)

local parent = script.Parent
local GetImageSetData = require(parent.Generated.GetImageSetData)

if not success then
	resolutionScale = 1
end

if GuiService:IsTenFootInterface() then
	resolutionScale = 3
end

local function getResolutionScale()
	local _, resolutionScale2 = GetImageSetData(resolutionScale)
	return resolutionScale2
end

return getResolutionScale