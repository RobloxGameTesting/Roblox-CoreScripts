local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)

local GetFStringMomentsEmojiFallbackCatalogJSON = require(DataHydration.Moments.Flags.GetFStringMomentsEmojiFallbackCatalogJSON)
local FFlagMomentsEmojiSetsApi = require(DataHydration.Moments.FFlagMomentsEmojiSetsApi)
local FFlagMomentsReactToFeedItemV2 = require(DataHydration.Moments.FFlagMomentsReactToFeedItemV2)
local compiledMomentsEmojiFallbackCatalog = require(DataHydration.Moments.Util.compiledMomentsEmojiFallbackCatalog)
local decodeEmojiSets = require(DataHydration.Moments.Util.decodeEmojiSets)
local hardcodedMomentsEmojis = require(DataHydration.Moments.Util.hardcodedMomentsEmojis)
local parseMomentsEmojiFallbackCatalog = require(DataHydration.Moments.Util.parseMomentsEmojiFallbackCatalog)
local validateMomentsEmojiCatalog = require(DataHydration.Moments.Util.validateMomentsEmojiCatalog)

local getEmojiSetsResponse = decodeEmojiSets.decodeGetEmojiSetsResponse(
	compiledMomentsEmojiFallbackCatalog.COMPILED_MOMENTS_EMOJI_FALLBACK_API_PAYLOAD
)
local emojis = decodeEmojiSets.flattenEmojis(getEmojiSetsResponse)

local function shouldUseLegacyWireStringCatalog(): boolean -- 1 equivalent call inferred from this helper
	return not FFlagMomentsEmojiSetsApi
end

local function shouldUseUuidFallbackCatalog() -- 1 equivalent call inferred from this helper
	return FFlagMomentsReactToFeedItemV2
end

local function resolveFromCachedResponse(p) -- 1 equivalent call inferred from this helper
	if not validateMomentsEmojiCatalog.isValidCachedGetEmojiSetsResponse(p) then
		return nil
	end
	return decodeEmojiSets.flattenEmojis(p)
end

local function resolveFromFString() -- 1 equivalent call inferred from this helper
	return parseMomentsEmojiFallbackCatalog.parseMomentsEmojiFallbackCatalogJson(
		GetFStringMomentsEmojiFallbackCatalogJSON()
	)
end

local function resolveMomentsEmojiCatalog(p)
	if shouldUseLegacyWireStringCatalog() then -- inferred equivalent call
		return {
			emojis = hardcodedMomentsEmojis,
			source = "legacy",
		}
	end

	local emojis2 = resolveFromCachedResponse(p) -- inferred equivalent call
	if emojis2 ~= nil then
		return {
			emojis = emojis2,
			source = "cache",
		}
	elseif shouldUseUuidFallbackCatalog() then -- inferred equivalent call
		local emojis3 = resolveFromFString() -- inferred equivalent call
		if emojis3 ~= nil then
			return {
				emojis = emojis3,
				source = "fstring",
			}
		end

		return {
			emojis = emojis,
			source = "compiled",
		}
	end

	return {
		emojis = hardcodedMomentsEmojis,
		source = "legacy",
	}
end

return {
	resolveMomentsEmojiCatalog = resolveMomentsEmojiCatalog,
	shouldUseLegacyWireStringCatalog = shouldUseLegacyWireStringCatalog,
	shouldUseUuidFallbackCatalog = shouldUseUuidFallbackCatalog,
}