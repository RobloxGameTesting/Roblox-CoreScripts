local GuiService = game:GetService("GuiService")

local function isFocusInContainer(ancestor): boolean
	local selectedCoreObject = GuiService.SelectedCoreObject
	local v = ancestor and selectedCoreObject
	if v then
		return (selectedCoreObject == ancestor or selectedCoreObject:IsDescendantOf(ancestor))
			and selectedCoreObject:FindFirstAncestorOfClass("CoreGui") ~= nil
	end
	return false
end

return isFocusInContainer