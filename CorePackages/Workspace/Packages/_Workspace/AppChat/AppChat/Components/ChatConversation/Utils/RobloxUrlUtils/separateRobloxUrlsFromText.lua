local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local addMessage = require(script.Parent.Parent.Parent.Utils.addMessage)

local RobloxUrlMap = require(script.Parent.RobloxUrlMap)
local Constants = require(script.Parent.Constants)
local FFlagAppChatFullPlaintextBeforeGameCards = require(AppChat.Flags.FFlagAppChatFullPlaintextBeforeGameCards)
local FFlagAppChatShareLinkV2Fallbacks = require(AppChat.Flags.FFlagAppChatShareLinkV2Fallbacks)

local UrlMatching = require(parent.UrlMatching)
local Cryo = require(parent.Cryo)
local Text = require(parent.AppCommonLib).Text

local UrlProcessor = UrlMatching.UrlProcessor
local constants = UrlMatching.Constants
local Regex = UrlMatching.Regex

local text = Regex.DASH .. Constants.LOCALE_COUNTRY_PATTERN

local zeroOrOne = Regex.zeroOrOneOf(Regex.SLASH .. Constants.LOCALE_LANGUAGE_PATTERN .. Regex.zeroOrOneOf(text))
local mapped = Cryo.List.map(Constants.ROBLOX_DOMAIN_PATTERNS, function(robloxDomainPattern: string)
	return robloxDomainPattern .. zeroOrOne
end)
local urlProcessor = UrlProcessor.new({
	domainsPatterns = mapped,
	protocolStrict = false,
	subdomainPatterns = { constants.ANY_DOMAIN_NAME },
	subdomainStrict = false,
	trimPunctuation = true,
}, RobloxUrlMap)

local function prepareMatchesForMessages(p, text: string) -- 1 equivalent call inferred from this helper
	return Cryo.List.filterMap(p, function(data)
		local result = data.result
		if result == nil then
			return nil
		end
		if result.shareLink and result.shareLink.version == 2 then
			return Cryo.Dictionary.join(data, {
				result = Cryo.Dictionary.join(result, {
					shareLink = Cryo.Dictionary.join(result.shareLink, {
						url = text:sub(data.startIndex, data.endIndex),
					}),
				}),
			})
		end
		return data
	end)
end

return function(text: string)
	local list = {}
	local result = urlProcessor:process(text)

	if FFlagAppChatShareLinkV2Fallbacks then
		result = prepareMatchesForMessages(result, text) -- inferred equivalent call
	end

	if FFlagAppChatFullPlaintextBeforeGameCards then
		list = addMessage(list, text)
		for _, v in result do
			table.insert(list, v.result)
		end
		return list
	end
	if result == nil or #result == 0 then
		return addMessage(list, text)
	end

	local v = 1

	for _, v2 in result do
		list = addMessage(list, Text.Trim(text:sub(v, v2.startIndex - 1)))

		table.insert(list, v2.result)
		v = v2.endIndex + 1
	end

	return addMessage(list, Text.Trim(text:sub(v)))
end