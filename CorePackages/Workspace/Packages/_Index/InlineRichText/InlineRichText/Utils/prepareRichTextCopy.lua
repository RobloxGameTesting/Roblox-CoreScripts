local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local FFlagInlineRichTextSkipPlaintextEscape = require(parent.SharedFlags).FFlagInlineRichTextSkipPlaintextEscape

local result = utf8.char(8220)
local result2 = utf8.char(8221)
local result3 = utf8.char(8217)

local function decodeQuoteEntities(text: string): (string, number)
	local text2 = text:gsub("&amp;quot;", '"'):gsub("&amp;apos;", "'")
	text2 = text2:gsub("&quot;", '"'):gsub("&apos;", "'")
	return text2:gsub("&#34;", '"'):gsub("&#39;", "'")
end

local function toTypographicQuotesOutsideTags(quoteEntities: string): string
	local list = {}
	local flag = false
	local flag2 = true

	for i = 1, #quoteEntities do
		local char = quoteEntities:sub(i, i)
		if char == "<" then
			flag = true
			table.insert(list, char)
		elseif char == ">" then
			flag = false
			table.insert(list, char)
		elseif flag then
			table.insert(list, char)
		elseif char == '"' then
			table.insert(list, if flag2 then result else result2)
			flag2 = not flag2
		elseif char == "'" then
			table.insert(list, result3)
		else
			table.insert(list, char)
		end
	end

	return table.concat(list)
end

local function prepareRichTextCopy(text: string)
	local quoteEntities = decodeQuoteEntities(text)
	if FFlagInlineRichTextSkipPlaintextEscape then
		return quoteEntities
	end
	return toTypographicQuotesOutsideTags(quoteEntities)
end

return prepareRichTextCopy