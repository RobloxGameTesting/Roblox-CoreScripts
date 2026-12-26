local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local MomentsStoreTypes = require(DataHydration.Moments.MomentsStoreTypes)
local hardcodedMomentsEmojis = require(DataHydration.Moments.Util.hardcodedMomentsEmojis)
local resolveEmoteId = require(DataHydration.Moments.Util.resolveEmoteId)
local resolveMomentsEmojiCatalog = require(DataHydration.Moments.Util.resolveMomentsEmojiCatalog)
local FFlagMomentsEmojiSetsApi = require(DataHydration.Moments.FFlagMomentsEmojiSetsApi)

local ReactionType = MomentsTypes.Enums.ReactionType

local set = {}
for _, key in ReactionType do
	set[key] = true
end

local function isValidReactionType(key: string): boolean -- 1 equivalent call inferred from this helper
	return set[key] == true or set[resolveEmoteId.normalizeName(key)] == true
end

local function asReactionType(p: string) -- 4 equivalent calls inferred from this helper
	local name = resolveEmoteId.normalizeName(p)
	if set[name] then
		return name
	end
	return nil
end

local function convertReactionCountsArray(reaction_counts, emojis)
	local result = {}
	local flag = false
	local userReaction

	for _, reaction_count in reaction_counts do
		if type(reaction_count) ~= "table" then
			continue
		end

		local count = reaction_count.count
		if type(count) ~= "number" or count <= 0 then
			continue
		end

		local reactionType
		if type(reaction_count.name) == "string" then
			reactionType = asReactionType(reaction_count.name) -- inferred equivalent call
		end
		if reactionType == nil then
			local emote_id = reaction_count.emote_id or reaction_count.emoteId
			if type(emote_id) == "string" then
				local reactionTypeForEmoteId = resolveEmoteId.reactionTypeForEmoteId(emojis, emote_id)
				if reactionTypeForEmoteId ~= nil then
					reactionType = asReactionType(reactionTypeForEmoteId) -- inferred equivalent call
				end
			end
		end

		if reactionType == nil then
			continue
		end

		result[reactionType] = count
		flag = true

		local reacted = reaction_count.has_user_reacted
		if reacted == nil then
			reacted = reaction_count.hasUserReacted
		end
		if reacted == true then
			userReaction = reactionType
		end
	end

	if userReaction ~= nil then
		result.userReaction = userReaction
		flag = true
	end

	if not flag then
		return nil
	end

	return result
end

local function convertLegacyApiReactions(reactions)
	local result = {}
	local flag = false

	local counts = reactions.counts
	if type(counts) == "table" then
		for k, count in counts do
			if type(k) == "string" and type(count) == "number" and count > 0 then
				if FFlagMomentsEmojiSetsApi then
					if isValidReactionType(k) then -- inferred equivalent call
						local reactionType = asReactionType(k) -- inferred equivalent call
						if reactionType ~= nil then
							result[reactionType] = count
							flag = true
						end
					end
				elseif set[k] then
					result[k] = count
					flag = true
				end
			end
		end
	end

	local userReaction = reactions.userReaction or reactions.viewerReaction
	if type(userReaction) == "string" then
		if FFlagMomentsEmojiSetsApi then
			local userReaction2 = asReactionType(userReaction) -- inferred equivalent call
			if userReaction2 ~= nil then
				result.userReaction = userReaction2
				flag = true
			end
		elseif set[userReaction] then
			result.userReaction = userReaction
			flag = true
		end
	end

	if not flag then
		return nil
	end

	return result
end

local function convertApiReactions(reactions, emojis) -- 1 equivalent call inferred from this helper
	if type(reactions) ~= "table" then
		return nil
	end

	if FFlagMomentsEmojiSetsApi then
		local reaction_counts = reactions.reaction_counts or reactions.reactionCounts
		if type(reaction_counts) == "table" then
			local reactionCountsArray = convertReactionCountsArray(reaction_counts, emojis)
			if reactionCountsArray ~= nil then
				return reactionCountsArray
			end
		end
	end

	return convertLegacyApiReactions(reactions)
end

local function extractReactionsByMomentId(items)
	local apiReactionsByEntityId = {}

	local emojis
	if FFlagMomentsEmojiSetsApi then
		emojis = resolveMomentsEmojiCatalog.resolveMomentsEmojiCatalog(nil).emojis
	else
		emojis = hardcodedMomentsEmojis
	end

	if items == nil then
		return apiReactionsByEntityId
	end

	for _, item in items do
		local entityId = item.entityId or item.id
		if entityId ~= nil then
			local apiReactions = convertApiReactions(item.reactions, emojis) -- inferred equivalent call
			if apiReactions ~= nil then
				apiReactionsByEntityId[entityId] = apiReactions
			end
		end
	end

	return apiReactionsByEntityId
end

return extractReactionsByMomentId