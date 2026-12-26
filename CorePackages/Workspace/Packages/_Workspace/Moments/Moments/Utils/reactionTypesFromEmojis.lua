local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local FFlagMomentsFeedHeartReactions = require(Moments.Flags.FFlagMomentsFeedHeartReactions)

local ReactionType = MomentsCommon.Enums.ReactionType
local defineFastFlag = game:DefineFastFlag("MomentsUpdateReactionTrayOrder", false)

local byEmojiName = {
	[ReactionType.ThumbsUp] = not FFlagMomentsFeedHeartReactions,
	[ReactionType.Heart] = true,
	[ReactionType.LaughJoy] = true,
	[ReactionType.Wow] = true,
	[ReactionType.Cry] = true,
	[ReactionType.Fire] = true,
	[ReactionType.Skull] = true,
}

local list = {
	ReactionType.ThumbsUp,
	ReactionType.Heart,
	ReactionType.LaughJoy,
	ReactionType.Wow,
	ReactionType.Cry,
	ReactionType.Fire,
	ReactionType.Skull,
}

local v = list
if FFlagMomentsFeedHeartReactions then
	local list2 = {}
	for _, item in list do
		if item ~= ReactionType.ThumbsUp then
			table.insert(list2, item)
		end
	end
	v = list2
end

local function normalizeEmojiName(name: string) -- 1 equivalent call inferred from this helper
	local text = string.gsub(string.lower(name), "%-", "")
	if text == "crying" then
		return "cry"
	end
	return text
end

local function reactionTypesFromEmojis(items)
	local list = {}

	local emojiNameSet = {}
	for _, item in items do
		local emojiName = normalizeEmojiName(item.name) -- inferred equivalent call
		if byEmojiName[emojiName] then
			table.insert(list, emojiName)
			emojiNameSet[emojiName] = true
		end
	end

	if defineFastFlag then
		list = {}
		for _, v2 in v do
			if emojiNameSet[v2] then
				table.insert(list, v2)
			end
		end
	elseif FFlagMomentsFeedHeartReactions and emojiNameSet[ReactionType.Heart] and list[1] ~= ReactionType.Heart then
		local list2 = { ReactionType.Heart }
		for _, item in list do
			if item ~= ReactionType.Heart then
				table.insert(list2, item)
			end
		end
		list = list2
	end

	if #list == 0 then
		return v
	end

	return list
end

return {
	reactionTypesFromEmojis = reactionTypesFromEmojis,
	PICKER_REACTION_ORDER = v,
}