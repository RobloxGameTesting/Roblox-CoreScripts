local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local decodeEmojiSets = require(script.Parent.decodeEmojiSets)
local resolveEmoteId = require(script.Parent.resolveEmoteId)

local ReactionType = MomentsTypes.Enums.ReactionType

local list = {
	ReactionType.ThumbsUp,
	ReactionType.Heart,
	ReactionType.LaughJoy,
	ReactionType.Wow,
	ReactionType.Cry,
	ReactionType.Fire,
	ReactionType.Skull,
}

local function isUuidLikeEmoteId(emoteIdForReaction: string): boolean -- 1 equivalent call inferred from this helper
	return string.find(emoteIdForReaction, "-", 1, true) ~= nil
end

local function isValidMomentsEmojiCatalog(flattenedEmojis): boolean
	if #flattenedEmojis == 0 then
		return false
	end

	for i = 1, #list do
		local item = list[i]
		local emoteIdForReaction = resolveEmoteId.resolveEmoteIdForReaction(flattenedEmojis, item)
		if emoteIdForReaction == item or not isUuidLikeEmoteId(emoteIdForReaction) then -- inferred equivalent call
			return false
		end
	end

	return true
end

local function isValidGetEmojiSetsResponseShape(p)
	if type(p) ~= "table" or type(p.emoji_sets) ~= "table" or #p.emoji_sets == 0 then
		return false
	end

	local getEmojiSetsResponse = decodeEmojiSets.decodeGetEmojiSetsResponse(p)
	return isValidMomentsEmojiCatalog(decodeEmojiSets.flattenEmojis(getEmojiSetsResponse))
end

local function isValidCachedGetEmojiSetsResponse(p)
	if p == nil then
		return false
	end
	return isValidMomentsEmojiCatalog(decodeEmojiSets.flattenEmojis(p))
end

return {
	isValidMomentsEmojiCatalog = isValidMomentsEmojiCatalog,
	isValidGetEmojiSetsResponseShape = isValidGetEmojiSetsResponseShape,
	isValidCachedGetEmojiSetsResponse = isValidCachedGetEmojiSetsResponse,
	isUuidLikeEmoteId = isUuidLikeEmoteId,
}