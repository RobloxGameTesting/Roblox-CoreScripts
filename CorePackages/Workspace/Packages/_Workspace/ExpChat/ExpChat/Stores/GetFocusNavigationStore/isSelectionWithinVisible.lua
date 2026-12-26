local function isSelectionWithinVisible(instance, ancestor): boolean
	if instance == nil or ancestor == nil then
		return false
	end
	if instance ~= ancestor and not instance:IsDescendantOf(ancestor) then
		return false
	end
	local guiObject = instance
	while guiObject ~= nil do
		if guiObject:IsA("GuiObject") and not guiObject.Visible then
			return false
		end
		if guiObject == ancestor then
			break
		end
		guiObject = guiObject.Parent
	end
	return true
end

return isSelectionWithinVisible