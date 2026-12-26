local HttpService = game:GetService("HttpService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")

local chatTypes = require(script.Parent.chatTypes)
local isUnknownMimeType = require(BuildExperience.FilePicker.isUnknownMimeType)
local readTextFileAsync = require(BuildExperience.FilePicker.readTextFileAsync)

local loadErrors = {
	NotText = "NotSupported",
	Empty = "NotSupported",
	TooLarge = "TooLarge",
}

local function createUri(p: string): string -- 2 equivalent calls inferred from this helper
	return `picked-file:{HttpService:GenerateGUID(false)}/{p}`
end

local function create(p: string, text: string, mimeType: string)
	return {
		type = "resource",
		resource = {
			uri = createUri(p), -- inferred equivalent call
			text = text,
			mimeType = mimeType,
		},
	}
end

local function createLoading(p: string)
	return {
		type = "resource",
		resource = {
			uri = createUri(p), -- inferred equivalent call
			text = "",
		},
		loadStatus = "Loading",
	}
end

local function settle(p, p2, p3: string)
	if p2.status ~= "Success" then
		return {
			type = "resource",
			resource = p.resource,
			loadStatus = "Error",
			loadError = loadErrors[p2.status] or "LoadFailed",
		}
	end
	return {
		type = "resource",
		resource = {
			uri = p.resource.uri,
			text = p2.text,

			mimeType = isUnknownMimeType(p3) and "text/plain" or p3,
		},
	}
end

local function getFileName(p)
	if p.type ~= "resource" or string.sub(p.resource.uri, 1, 12) ~= "picked-file:" then
		return nil
	end
	return string.match(p.resource.uri, "^[^/]*/(.+)$")
end

local function getId(p)
	if p.type ~= "resource" or string.sub(p.resource.uri, 1, 12) ~= "picked-file:" then
		return nil
	end
	return string.match(p.resource.uri, "^[^/]*", 13)
end

return {
	create = create,
	createLoading = createLoading,
	settle = settle,
	getFileName = getFileName,
	getId = getId,
}