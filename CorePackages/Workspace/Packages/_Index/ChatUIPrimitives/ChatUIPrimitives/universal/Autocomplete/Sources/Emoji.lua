local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local EmojiList = require(parent.EmojiList)

local AutocompleteTypes = require(script.Parent.Parent.AutocompleteTypes)
local internalProviders = require(ChatUIPrimitives.Components.ChatInputBar.Autocomplete.internalProviders)
local utf8Range = require(script.Parent.Parent.utf8Range)

local function isWordBoundary(charAt: string): boolean -- 1 equivalent call inferred from this helper
	return charAt == " " or charAt == "\n"
end

local function matchEmojiTrigger(value: string, p: number)
	local result = utf8.len(value)
	if result == nil or p < 2 or p > result + 1 then
		return nil
	end

	local limit = 1
	for i = p - 1, 1, -1 do
		local charAt = utf8Range.charAt(value, i)
		if charAt == nil then
			return nil
		elseif isWordBoundary(charAt) then -- inferred equivalent call
			limit = i + 1
			break
		end
	end

	local function matchFrom(replaceStart: number) -- 2 equivalent calls inferred from this helper
		if p - replaceStart < 3 then
			return nil
		end
		local query = utf8Range.slice(value, replaceStart, p - 1)
		if query == nil then
			return nil
		end
		return {
			query = query,
			replaceStart = replaceStart,
			replaceFinish = p - 1,
		}
	end

	local charAt = utf8Range.charAt(value, limit)
	if charAt == nil then
		return nil
	end
	if charAt == ":" then
		return matchFrom(limit) -- inferred equivalent call
	end

	local foundIndex
	for i = p - 1, limit, -1 do
		if utf8Range.charAt(value, i) == ":" then
			foundIndex = i
			break
		end
	end
	if foundIndex == nil then
		return nil
	end
	return matchFrom(foundIndex) -- inferred equivalent call
end

local function matchEmojiCompletion(value: string, p: number)
	local result = utf8.len(value)
	if result == nil or p - 1 < 3 or result < p - 1 then
		return nil
	end
	if utf8Range.charAt(value, p - 1) ~= ":" then
		return nil
	end
	local text = utf8Range.slice(value, 1, p - 1)
	if text == nil then
		return nil
	end
	local start, _, text2 = string.find(text, ":([^:%s]+):$")
	if text2 == nil or start == nil then
		return nil
	end
	local emoji = EmojiList[string.lower(text2)]
	if emoji == nil then
		return nil
	end
	local result2 = utf8.len(string.sub(text, 1, start - 1))
	if result2 == nil then
		return nil
	end
	return {
		replacement = emoji.base,
		replaceStart = result2 + 1,
		replaceFinish = p - 1,
	}
end

local function compareEmojiPopularity(text: string, text2: string): boolean
	local popularity = EmojiList[string.sub(text, 2)].popularity
	local popularity2 = EmojiList[string.sub(text2, 2)].popularity
	if popularity == popularity2 then
		return text < text2
	end
	return popularity < popularity2
end

local function searchEmojis(p: string)
	return internalProviders.searchSortedArray(internalProviders.getEmojiStructure(), p, compareEmojiPopularity)
end

local function selectEmoji(text: string)
	local emoji = EmojiList[string.sub(text, 2)]
	return {
		kind = "insert",
		text = if emoji == nil then text else emoji.base,
	}
end

local function renderEmojiEntry(text: string, _: boolean)
	local text2 = string.sub(text, 2)
	local emoji = EmojiList[text2]
	return React.createElement(
		Foundation.View,
		{ tag = "row align-y-center gap-large size-full" },
		{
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
		}
	)
end

local function emoji(p)
	assert(type(p.id) == "string" and p.id ~= "", "AutocompleteSources.emoji requires an id")
	return {
		id = p.id,
		matchTrigger = matchEmojiTrigger,
		search = searchEmojis,
		select = selectEmoji,
		renderEntry = renderEmojiEntry,
		matchCompletion = matchEmojiCompletion,
	}
end

return emoji