local function getLoadedFileService()
	if not game:GetEngineFeature("LoadedFileServiceEnabled") then
		return nil
	end

	local LoadedFileService = game:GetService("LoadedFileService")
	return LoadedFileService
end

return getLoadedFileService