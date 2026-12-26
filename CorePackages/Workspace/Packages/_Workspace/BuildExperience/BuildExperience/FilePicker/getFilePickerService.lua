local function getFilePickerService()
	if not game:GetEngineFeature("FilePickerServiceEnabled") then
		return nil
	end
	return game:GetService("FilePickerService")
end

return getFilePickerService