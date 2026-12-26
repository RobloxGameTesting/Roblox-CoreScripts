local function getFirstFocusableDescendant(instance)
	for _, guiObject in instance:GetDescendants() do
		if guiObject:IsA("GuiObject") and guiObject.Selectable and guiObject.Visible then
			return guiObject
		end
	end
	return nil
end

return getFirstFocusableDescendant