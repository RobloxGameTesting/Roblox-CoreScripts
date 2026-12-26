local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Cryo = require(parent.Cryo)
local EmojiList = require(parent.EmojiList)

local Trie = require(script.Parent.Trie)

local function buildUnifiedTrie(items, flag: boolean?)
	local trie = Trie.new()
	if items then
		for _, item in items do
			trie:insert(item:lower())
		end
	end
	if flag then
		for _, v in Cryo.Dictionary.keys(EmojiList) do
			trie:insert(":" .. v)
		end
	end
	return trie
end

local function buildEmojiArray()
	local texts = {}
	for _, v in Cryo.Dictionary.keys(EmojiList) do
		table.insert(texts, ":" .. v)
	end
	table.sort(texts)
	return texts
end

local function buildCommandTrie(items)
	local trie = Trie.new()
	for _, item in items do
		trie:insert(item:lower())
	end
	return trie
end

local emojiArray
local function getEmojiStructure()
	if not emojiArray then
		emojiArray = buildEmojiArray()
	end
	return emojiArray
end

local function matchTrigger(text: string, p: number)
	if p < 2 then
		return nil
	end
	local replaceStart = 1
	for i = p - 1, 1, -1 do
		local char = string.sub(text, i, i)
		if char == " " or char == "\n" then
			replaceStart = i + 1
			break
		end
	end
	local char = string.sub(text, replaceStart, replaceStart)
	if char == "/" then
		if replaceStart ~= 1 then
			return nil
		end
	elseif char == ":" then
		if p - replaceStart < 3 then
			return nil
		end
	else
		local foundIndex
		for i = p - 1, replaceStart, -1 do
			if string.sub(text, i, i) == ":" then
				foundIndex = i
				break
			end
		end
		if not foundIndex or p - foundIndex < 3 then
			return nil
		end
		replaceStart = foundIndex
	end
	return {
		query = string.sub(text, replaceStart, p - 1),
		replaceStart = replaceStart,
		replaceFinish = p - 1,
	}
end

local function matchColonCompletion(text: string, p: number)
	if p - 1 < 3 then
		return nil
	end
	if string.sub(text, p - 1, p - 1) ~= ":" then
		return nil
	end
	local text2 = string.sub(text, 1, p - 1)
	local start, _, text3 = string.find(text2, ":([^:%s]+):$")
	if not text3 then
		return nil
	end
	local emoji = EmojiList[string.lower(text3)]
	if emoji then
		return {
			replacement = emoji.base,
			replaceStart = start,
			replaceFinish = p - 1,
		}
	end
	return nil
end

local function search(command, text: string) -- 1 equivalent call inferred from this helper
	local list = command:autocomplete(text:lower())
	table.sort(list, function(a: string, b: string): boolean
		local flag = string.sub(a, 1, 1) == ":"
		local flag2 = string.sub(b, 1, 1) == ":"
		if flag and flag2 then
			local popularity = EmojiList[string.sub(a, 2)].popularity
			local popularity2 = EmojiList[string.sub(b, 2)].popularity
			if popularity == popularity2 then
				return a < b
			end
			return popularity < popularity2
		end
		return a < b
	end)
	return list
end

local function searchSortedArray(emoji, text: string, comparator)
	local text2 = text:lower()
	local len = #text2

	local start, v = 1, #emoji + 1
	while start < v do
		local v2 = (start + v) // 2
		if text2 > emoji[v2] then
			start = v2 + 1
		else
			v = v2
		end
	end

	local texts = {}
	for i = start, #emoji do
		local text3 = emoji[i]
		if string.sub(text3, 1, len) ~= text2 then
			break
		end
		table.insert(texts, text3)
	end

	if comparator then
		table.sort(texts, comparator)
	end
	return texts
end

local function compareEmojiPopularity(text: string, text2: string): boolean
	local popularity = EmojiList[string.sub(text, 2)].popularity
	local popularity2 = EmojiList[string.sub(text2, 2)].popularity
	if popularity == popularity2 then
		return text < text2
	end
	return popularity < popularity2
end

local function searchStructures(p, text: string)
	if string.sub(text, 1, 1) == ":" then
		if not p.emoji then
			return {}
		end
		return searchSortedArray(p.emoji, text, compareEmojiPopularity)
	end
	if not p.command then
		return {}
	end

	return search(p.command, text) -- inferred equivalent call
end

local function formatReplacement(text: string)
	if string.sub(text, 1, 1) == ":" then
		return EmojiList[string.sub(text, 2)].base
	end
	return text
end

local function renderEntry(text: string, _: boolean)
	if string.sub(text, 1, 1) == ":" then
		local text2 = string.sub(text, 2)
		local emoji = EmojiList[text2]
		return React.createElement(Foundation.View, {
			tag = "row align-y-center gap-large",
			Size = UDim2.fromScale(1, 1),
		}, {
			glyph = React.createElement(Foundation.Text, {
				tag = "auto-xy text-body-medium content-emphasis",
				Text = if emoji then emoji.base else "",
				LayoutOrder = 1,
			}),
			name = React.createElement(Foundation.Text, {
				tag = "auto-xy text-body-medium content-emphasis",
				Text = text2,
				LayoutOrder = 2,
			}),
		})
	end
	return React.createElement(Foundation.Text, {
		tag = "text-body-medium text-align-x-left content-emphasis",
		Text = text,
		Size = UDim2.fromScale(1, 1),
	})
end

return {
	buildTrie = buildUnifiedTrie,
	buildEmojiArray = buildEmojiArray,
	buildCommandTrie = buildCommandTrie,
	getEmojiStructure = getEmojiStructure,
	matchTrigger = matchTrigger,
	matchColonCompletion = matchColonCompletion,
	search = search,
	searchSortedArray = searchSortedArray,
	searchStructures = searchStructures,
	formatReplacement = formatReplacement,
	renderEntry = renderEntry,
}