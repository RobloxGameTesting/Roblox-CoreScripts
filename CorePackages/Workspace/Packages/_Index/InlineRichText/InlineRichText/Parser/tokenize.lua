local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent
local Types = require(InlineRichText.Types)

local TokenName = require(InlineRichText.Enums.TokenName)
local parseXmlAttributes = require(InlineRichText.Parser.parseXmlAttributes)
local escapeRichFormatting = require(InlineRichText.Utils.escapeRichFormatting)
local unescapeRichFormatting = require(InlineRichText.Utils.unescapeRichFormatting)

local FFlagInlineRichTextSkipPlaintextEscape = require(parent.SharedFlags).FFlagInlineRichTextSkipPlaintextEscape

local _ = {
	Open = "OPEN",
	Close = "CLOSE",
	OpenClose = "OPEN_CLOSE",
}

local list = {
	{
		name = "OPEN_CLOSE",
		pattern = "^<([%w-]+)%s?([^>]*)/>",
	},
	{
		name = "OPEN",
		pattern = "^<([%w-]+)%s?([^>]*)>",
	},
	{
		name = "CLOSE",
		pattern = "^</([%w-]+)%s?([^>]*)>",
	},
}

local functions = {}
function functions.OPEN(list, text: string, p: string)
	local attributes = parseXmlAttributes(p)
	table.insert(list, {
		name = TokenName.Open,
		text = text,
		attributes = attributes,
	})
end
function functions.CLOSE(list, text: string)
	table.insert(list, {
		name = TokenName.Close,
		text = text,
		attributes = {},
	})
end
function functions.OPEN_CLOSE(list, text: string, p: string)
	local attributes = parseXmlAttributes(p)
	table.insert(list, {
		name = TokenName.Open,
		text = text,
		attributes = attributes,
	})
	table.insert(list, {
		name = TokenName.Close,
		text = text,
		attributes = {},
	})
end

local function tokenize(text: string)
	local v = 0
	local lastValue = 0
	local result = {}
	local text2 = string.gsub(text, "\n+", " ")

	for match in string.gmatch(text2, "()<") do
		if match < v then
			continue
		end
		v = match
		local found = false
		for _, item in list do
			local name = item.name
			local pattern = item.pattern
			local start, finish = string.find(text2, pattern, v)
			if not start or not finish then
				continue
			end

			local list2 = { string.match(text2, pattern, v) }
			local item2 = list2[1]
			local item3 = list2[2] or ""
			if item2 then
				if v ~= lastValue then
					local text3 = string.sub(text2, lastValue, v - 1)
					table.insert(result, {
						name = TokenName.Text,
						text = if FFlagInlineRichTextSkipPlaintextEscape
							then unescapeRichFormatting(text3)
							else escapeRichFormatting(text3),
						attributes = {},
					})
				end

				if item2 == "br" then
					if name == "OPEN" or name == "OPEN_CLOSE" then
						table.insert(result, {
							name = TokenName.Break,
							text = "",
							attributes = {},
						})
					end
				else
					functions[name](result, item2, item3)
				end

				v += finish - start + 1
				lastValue = v
				found = true
				break
			end
		end
		if not found then
			v += 1
		end
	end
	local v2 = #text2 + 1

	if v2 ~= lastValue then
		local text3 = string.sub(text2, lastValue, v2 - 1)
		table.insert(result, {
			name = TokenName.Text,
			text = if FFlagInlineRichTextSkipPlaintextEscape
				then unescapeRichFormatting(text3)
				else escapeRichFormatting(text3),
			attributes = {},
		})
	end

	if result[1] and result[1].name == TokenName.Text and result[1].text == "" then
		table.remove(result, 1)
	end

	return result
end

return tokenize