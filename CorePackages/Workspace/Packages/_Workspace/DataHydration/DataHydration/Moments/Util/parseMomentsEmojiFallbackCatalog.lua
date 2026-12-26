local HttpService = game:GetService("HttpService")

local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local decodeEmojiSets = require(script.Parent.decodeEmojiSets)
local validateMomentsEmojiCatalog = require(script.Parent.validateMomentsEmojiCatalog)

local function parseMomentsEmojiFallbackCatalogJson(value: string)
	if value == "" then
		return nil
	end

	local success, result = pcall(HttpService.JSONDecode, HttpService, value)
	if not success or not validateMomentsEmojiCatalog.isValidGetEmojiSetsResponseShape(result) then
		return nil
	end

	return decodeEmojiSets.flattenEmojis(decodeEmojiSets.decodeGetEmojiSetsResponse(result))
end

return { parseMomentsEmojiFallbackCatalogJson = parseMomentsEmojiFallbackCatalogJson }