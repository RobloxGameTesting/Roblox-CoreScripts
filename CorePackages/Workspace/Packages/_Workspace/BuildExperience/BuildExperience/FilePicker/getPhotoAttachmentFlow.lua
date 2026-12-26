local BuildExperience = script:FindFirstAncestor("BuildExperience")

local FFlagBuildChatCompressPhotos = require(BuildExperience.Flags.FFlagBuildChatCompressPhotos)
local PhotoEngineFeatures = require(script.Parent.PhotoEngineFeatures)

local function getPhotoAttachmentFlow(): string?
	if not PhotoEngineFeatures.isReadImageContentSupported() then
		return nil
	end
	if FFlagBuildChatCompressPhotos and PhotoEngineFeatures.isCompressionSupported() then
		return "Compressed"
	end
	if PhotoEngineFeatures.isLoadedFileContentSupported() then
		return "Uncompressed"
	end
	return nil
end

return getPhotoAttachmentFlow