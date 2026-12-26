local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Signals = require(parent.Signals)

local FFlagBuildChatAttachTextFiles = require(BuildExperience.Flags.FFlagBuildChatAttachTextFiles)

local function isRetryablePickedImageError(kind: string): boolean
	return kind == "UploadFailed" or kind == "ModerationTimedOut"
end

local function getResourceAttachmentUri(data)
	return if data.type == "resource_link" then data.uri else data.resource.uri
end

local function hasEmbeddedResourceAttachment(items): boolean
	for _, item in items do
		if item.type == "resource" and (not FFlagBuildChatAttachTextFiles or item.loadStatus == nil) then
			return true
		end
	end
	return false
end

local function hasPendingResourceAttachment(items): boolean
	for _, item in items do
		if item.type == "resource" and item.loadStatus ~= nil then
			return true
		end
	end
	return false
end

local function makeAssistantTurnAnchorKey(value: string?, p: number?): string?
	local v = value or "project"

	if p ~= nil then
		return `turn:{v}:sequence:{p}`
	end
	return nil
end

return {
	PENDING_USER_MESSAGE_ID_SUFFIX = ":pending",
	getResourceAttachmentUri = getResourceAttachmentUri,
	hasEmbeddedResourceAttachment = hasEmbeddedResourceAttachment,
	hasPendingResourceAttachment = hasPendingResourceAttachment,
	isRetryablePickedImageError = isRetryablePickedImageError,
	makeAssistantTurnAnchorKey = makeAssistantTurnAnchorKey,
}