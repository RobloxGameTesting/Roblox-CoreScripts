local function getTopmostFocusableDescendant(instance)
	local topmostFocusableDescendant
	for _, guiObject in instance:GetDescendants() do
		if
			guiObject:IsA("GuiObject")
			and guiObject.Selectable
			and guiObject.Visible
			and (
				topmostFocusableDescendant == nil
				or guiObject.AbsolutePosition.Y < topmostFocusableDescendant.AbsolutePosition.Y
				or guiObject.AbsolutePosition.Y == topmostFocusableDescendant.AbsolutePosition.Y
					and guiObject.AbsolutePosition.X < topmostFocusableDescendant.AbsolutePosition.X
			)
		then
			topmostFocusableDescendant = guiObject
		end
	end

	return topmostFocusableDescendant
end

return getTopmostFocusableDescendant