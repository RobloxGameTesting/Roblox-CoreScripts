local classNameSet = {
	ImageLabel = true,
	ImageButton = true,
	TextLabel = true,
	TextBox = true,
	TextButton = true,
	VideoFrame = true,
	ViewportFrame = true,
}

function isElementContentful(guiObject)
	if not guiObject.Visible or guiObject.BackgroundTransparency == 1 then
		return false
	end

	return classNameSet[guiObject.ClassName]
end

return isElementContentful