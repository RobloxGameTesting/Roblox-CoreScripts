local BuildExperience = script:FindFirstAncestor("BuildExperience")
local createBuildLibraryStore = require(BuildExperience.Stores.BuildLibrary.createBuildLibraryStore)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local clientDataModelCollector = require(BuildExperience.Chat.clientDataModelCollector)

local function toChatResource(data)
	return {
		path = if data.instance ~= nil then clientDataModelCollector.getInstancePath(data.instance) else data.path,
		displayName = data.displayName,
		className = data.className,
	}
end

local function toResourceUri(path: string): string -- 1 equivalent call inferred from this helper
	return "rbx-dm:" .. path
end

local function isResourceUri(text: string): boolean
	return string.sub(text, 1, 7) == "rbx-dm:"
end

local function toResourceAttachment(p)
	return {
		type = "resource_link",
		name = p.displayName,
		uri = toResourceUri(p.path), -- inferred equivalent call
		mimeType = "datamodel.instance/v1",
	}
end

return {
	toResourceUri = toResourceUri,
	isResourceUri = isResourceUri,
	toResourceAttachment = toResourceAttachment,
	toChatResource = toChatResource,
}