local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)

local function decodeEmoji(data)
	if type(data) ~= "table" then
		return nil
	end
	if type(data.id) ~= "string" or data.id == "" then
		return nil
	end
	if type(data.name) ~= "string" or data.name == "" then
		return nil
	end

	return {
		id = data.id,
		name = data.name,
		assetSource = if type(data.asset_source) == "string" then data.asset_source else nil,
		unicode = if type(data.unicode) == "string" then data.unicode else nil,
	}
end

local function decodeEmojiSet(emoji_set)
	if type(emoji_set) ~= "table" then
		return nil
	end
	if type(emoji_set.emoji_set_id) ~= "string" or emoji_set.emoji_set_id == "" then
		return nil
	end
	if type(emoji_set.emoji_set_name) ~= "string" or emoji_set.emoji_set_name == "" then
		return nil
	end

	local emojiPage = {}
	if type(emoji_set.emoji_page) == "table" then
		for _, data in emoji_set.emoji_page do
			local emoji = decodeEmoji(data)
			if emoji ~= nil then
				table.insert(emojiPage, emoji)
			end
		end
	end

	return {
		emojiSetId = emoji_set.emoji_set_id,
		emojiSetName = emoji_set.emoji_set_name,
		emojiPage = emojiPage,
		nextCursor = if type(emoji_set.next_cursor) == "string" then emoji_set.next_cursor else nil,
		previousCursor = if type(emoji_set.previous_cursor) == "string" then emoji_set.previous_cursor else nil,
	}
end

local function decodeGetEmojiSetsResponse(data)
	local emojiSets = {}
	if type(data) == "table" and type(data.emoji_sets) == "table" then
		for _, emoji_set in data.emoji_sets do
			local emojiSet = decodeEmojiSet(emoji_set)
			if emojiSet ~= nil then
				table.insert(emojiSets, emojiSet)
			end
		end
	end

	return {
		emojiSets = emojiSets,
		nextCursor = if type(data) == "table" and type(data.next_cursor) == "string" then data.next_cursor else nil,

		previousCursor =
			if type(data) == "table" and type(data.previous_cursor) == "string" then data.previous_cursor else nil,
	}
end

local function flattenEmojis(p)
	if p == nil then
		return {}
	end

	local result = {}
	for _, emojiSet in p.emojiSets do
		for _, v in emojiSet.emojiPage do
			table.insert(result, v)
		end
	end
	return result
end

return {
	decodeGetEmojiSetsResponse = decodeGetEmojiSetsResponse,
	flattenEmojis = flattenEmojis,
}