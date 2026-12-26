local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local UrlMatching = require(parent.UrlMatching)

local Regex = UrlMatching.Regex

local FFlagAppChatResolveShareLinkV2 = require(AppChat.Flags.FFlagAppChatResolveShareLinkV2)
local FFlagAppChatPlusReferralAssetCard = require(AppChat.Flags.FFlagAppChatPlusReferralAssetCard)
local FFlagAppChatEarlyTestingLinks = require(AppChat.Flags.FFlagAppChatEarlyTestingLinks)
local FFlagAppChatGenericShareLinkCard = require(AppChat.Flags.FFlagAppChatGenericShareLinkCard)

local list = { "ExperienceDetails" }
local pattern = FFlagAppChatGenericShareLinkCard and "[a-zA-Z0-9-]+" or "[a-fA-F0-9-]+"

local function isHexCode(code: string): boolean -- 2 equivalent calls inferred from this helper
	return string.match(code, "^[a-fA-F0-9-]+$") ~= nil
end

local function createGameLinkMessage(p)
	return {
		placeId = p.id,
		isEarlyTesting = if FFlagAppChatEarlyTestingLinks and p.isEarlyTesting == "true" then true else nil,
	}
end

local function createShareLinkMessage(data)
	if FFlagAppChatResolveShareLinkV2 then
		if data.v == "v2" then
			return {
				shareLink = { linkId = data.code, version = 2 },
			}
		end
		if data.type then
			if FFlagAppChatGenericShareLinkCard and not isHexCode(data.code) then -- inferred equivalent call
				return nil
			end
			return {
				shareLink = { linkId = data.code, linkType = data.type, version = 1 },
			}
		end
		return nil
	end
	return {
		shareLink = { linkId = data.code, linkType = data.type },
	}
end

local queryParams
if FFlagAppChatResolveShareLinkV2 then
	queryParams = {
		{ name = "code", pattern = pattern },
		{ name = "type", pattern = Regex.oneOf(list), optional = true },
		{ name = "v", pattern = Regex.oneOf({ "v2" }), optional = true },
	}
else
	queryParams = {
		{ name = "code", pattern = "[a-fA-F0-9]+" },
		{ name = "type", pattern = Regex.oneOf(list) },
	}
end

return {
	["/games"] = {
		pathParams = {
			{ name = "path", pattern = "games" },
			{ name = "id", pattern = "[0-9]+" },
			{ name = "name", pattern = "[a-zA-Z0-9_-]+", optional = true },
		},
		queryParams = if FFlagAppChatEarlyTestingLinks
			then {
				{ name = "isEarlyTesting", pattern = "true", optional = true },
			}
			else nil,

		paramCallback = createGameLinkMessage,
	},
	["/share"] = {
		queryParams = queryParams,
		paramCallback = createShareLinkMessage,
	},
	["/plus-referral"] = if FFlagAppChatPlusReferralAssetCard
		then {
			queryParams = queryParams,
			paramCallback = function(p)
				if not p.code or p.code == "" then
					return nil
				end
				if FFlagAppChatGenericShareLinkCard and not isHexCode(p.code) then -- inferred equivalent call
					return nil
				end
				return {
					shareLink = { linkId = p.code, linkType = "PlusReferral", version = 2 },
				}
			end,
		}
		else nil,
}