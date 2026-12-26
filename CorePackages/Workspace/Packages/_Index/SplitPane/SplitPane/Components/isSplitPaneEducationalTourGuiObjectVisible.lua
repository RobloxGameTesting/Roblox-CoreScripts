return function(p): boolean
	if p.Parent == nil then
		return false
	end

	local guiObject = p
	while guiObject ~= nil do
		if guiObject:IsA("GuiObject") and not guiObject.Visible then
			return false
		end
		guiObject = guiObject.Parent
	end
	return true
end