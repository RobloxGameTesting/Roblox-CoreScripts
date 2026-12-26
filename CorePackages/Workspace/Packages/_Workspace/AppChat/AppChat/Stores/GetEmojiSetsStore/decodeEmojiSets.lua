local function asTable(p) -- 5 equivalent calls inferred from this helper
	if type(p) ~= "table" then
		return nil
	end
	return p
end

local function decodeEmoji(p)
	local tbl = asTable(p) -- inferred equivalent call
	if tbl == nil then
		return nil
	end

	local id = tbl.id
	if type(id) ~= "string" or id == "" then
		return nil
	end
	local name = tbl.name
	if type(name) ~= "string" or name == "" then
		return nil
	end

	return {
		id = id,
		name = name,
	}
end

local function decodeEmojiSets(p)
	local emojis = {}
	local tbl = asTable(p) -- inferred equivalent call
	local tbl2 = if tbl ~= nil then asTable(tbl.emoji_sets) else nil -- inferred equivalent call
	if tbl2 == nil then
		return emojis
	end
	for _, v in tbl2 do
		local tbl3 = asTable(v) -- inferred equivalent call
		local tbl4 = if tbl3 ~= nil then asTable(tbl3.emoji_page) else nil -- inferred equivalent call
		if tbl4 ~= nil then
			for _, v2 in tbl4 do
				local emoji = decodeEmoji(v2)
				if emoji ~= nil then
					table.insert(emojis, emoji)
				end
			end
		end
	end
	return emojis
end

return decodeEmojiSets