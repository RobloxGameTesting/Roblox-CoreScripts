local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(script.Parent.chatTypes)
local FFlagBuildChatAttachPhotos = require(BuildExperience.Flags.FFlagBuildChatAttachPhotos)

local function getChatImageContent(data)
	if typeof(data.capture) == "Object" then
		return Content.fromObject(data.capture)
	end

	if FFlagBuildChatAttachPhotos and data.previewContent ~= nil then
		return data.previewContent
	end
	if data.uri == nil then
		if FFlagBuildChatAttachPhotos and data.id ~= nil then
			return nil
		end
		error("A chat image needs a capture object or a uri")
	end
	return data.uri
end

return getChatImageContent