local PhotoEngineFeatures = {}

function PhotoEngineFeatures.isReadImageContentSupported()
	return game:GetEngineFeature("ReadImageContentAsyncEnabled")
end

function PhotoEngineFeatures.isLoadedFileContentSupported()
	return game:GetEngineFeature("LoadedFileCreateDataModelContentEnabled")
end

function PhotoEngineFeatures.isCompressionSupported()
	return game:GetEngineFeature("LoadedFileServiceEnabled")
		and game:GetEngineFeature("LoadedFileServiceCompressSizeLimit")
end

return PhotoEngineFeatures