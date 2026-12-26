local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Http = require(parent.Http)
local HttpClient = require(parent.HttpClient)
local FStringArgusApiUrlBase = require(DataHydration.Moments.FStringArgusApiUrlBase)

local function normalizeBaseUrl(text: string): string -- 2 equivalent calls inferred from this helper
	if text:sub(#text) == "/" then
		return text:sub(1, #text - 1)
	end

	return text
end

local function normalizePath(text: string): string -- 1 equivalent call inferred from this helper
	if text:sub(1, 1) == "/" then
		return text
	end

	return `/{text}`
end

local function getFStringApiUrlBase() -- 1 equivalent call inferred from this helper
	local fStringArgusApiUrlBase = FStringArgusApiUrlBase()
	if fStringArgusApiUrlBase == "" then
		return nil
	end
	local baseUrl = normalizeBaseUrl(fStringArgusApiUrlBase) -- inferred equivalent call
	if baseUrl:match("^https?://") == nil then
		return nil
	end

	return baseUrl
end

local function constructApiUrl(value: string)
	assert(type(value) == "string", "path must be a string")
	local localPlayer = game:GetService("Players").LocalPlayer
	local fStringApiUrlBase = getFStringApiUrlBase() -- inferred equivalent call
	local baseUrl = normalizeBaseUrl(if fStringApiUrlBase ~= nil then fStringApiUrlBase else Http.Url.APIS_URL) -- inferred equivalent call
	local text = `{baseUrl}{normalizePath(value)}` -- inferred equivalent call

	if baseUrl ~= "https://apis.roblox.com" and localPlayer ~= nil then
		return text, { ["robloxctx-authenticated-userid"] = tostring(localPlayer.UserId) }
	end
	return text, nil
end

return constructApiUrl