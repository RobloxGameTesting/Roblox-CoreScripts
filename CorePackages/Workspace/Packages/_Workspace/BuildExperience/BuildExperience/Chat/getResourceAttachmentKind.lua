local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(script.Parent.chatTypes)
local LibraryTypes = require(BuildExperience.Components.Library.LibraryTypes)
local pastedTextAttachment = require(script.Parent.pastedTextAttachment)
local pickedTextFileAttachment = require(script.Parent.pickedTextFileAttachment)

local patterns = { "/developer-products/", "/game-passes/", "/experience-subscriptions/" }

local function isProductUri(uri: string): boolean
	for _, pattern in patterns do
		if string.find(uri, pattern, 1, true) ~= nil then
			return true
		end
	end
	return false
end

local function getResourceAttachmentKind(p): string
	if p.type == "resource_link" then
		if LibraryTypes.isResourceUri(p.uri) then
			return "Object"
		elseif isProductUri(p.uri) then
			return "MonetizationProduct"
		end
		return "Other"
	end
	if pastedTextAttachment.getPastedText(p) ~= nil then
		return "PastedText"
	elseif pickedTextFileAttachment.getFileName(p) ~= nil then
		return "File"
	end
	return "Other"
end

return getResourceAttachmentKind