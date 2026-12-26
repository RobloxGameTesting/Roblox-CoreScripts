local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local LibraryTypes = require(BuildExperience.Components.Library.LibraryTypes)
local pastedTextAttachment = require(BuildExperience.Chat.pastedTextAttachment)
local pickedTextFileAttachment = require(BuildExperience.Chat.pickedTextFileAttachment)
local getResourceAttachmentKind = require(BuildExperience.Chat.getResourceAttachmentKind)

local IconName = Foundation.Enums.IconName

local ClipboardPencil = IconName.ClipboardPencil
local TextTSerif = IconName.TextTSerif

local patterns = { "/developer-products/", "/game-passes/", "/experience-subscriptions/" }

local function isProductUri(uri: string): boolean
	for _, pattern in patterns do
		if string.find(uri, pattern, 1, true) ~= nil then
			return true
		end
	end
	return false
end

local function fromResourceAttachment(p)
	if FFlagBuildChatAttachmentTelemetry then
		local resourceAttachmentKind = getResourceAttachmentKind(p)
		if resourceAttachmentKind == "Object" then
			return IconName.Cube
		elseif resourceAttachmentKind == "MonetizationProduct" then
			return IconName.Robux
		elseif resourceAttachmentKind == "PastedText" then
			return ClipboardPencil
		elseif resourceAttachmentKind == "File" then
			return TextTSerif
		end
		return IconName.ChainLink
	end
	if p.type == "resource_link" then
		if LibraryTypes.isResourceUri(p.uri) then
			return IconName.Cube
		elseif isProductUri(p.uri) then
			return IconName.Robux
		end
		return IconName.ChainLink
	end
	if pastedTextAttachment.getPastedText(p) ~= nil then
		return ClipboardPencil
	elseif pickedTextFileAttachment.getFileName(p) ~= nil then
		return TextTSerif
	end
	return IconName.ChainLink
end

return {
	PastedText = ClipboardPencil,
	TextFile = TextTSerif,
	fromResourceAttachment = fromResourceAttachment,
}