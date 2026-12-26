local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local Constants = require(script.Parent.Parent.Constants)
local PostProcessTokens = require(script.Parent.PostProcessTokens)
local Utils = require(script.Parent.Utils)
local Flags = require(Markdown.Parent.MarkdownCore).Flags

local insert = table.insert

local nameSet = {
	ACTION = true,
	OPEN = true,
	CLOSE = true,
	OPEN_CLOSE = true,
}

local function createInlineCodeTracker(text: string)
	local lastValue = -1
	local lastCount
	local count = 0
	local currentPos = -1
	local found

	local function finishRun() -- 3 equivalent calls inferred from this helper
		if count == 0 then
			return
		end

		if lastCount == nil then
			lastCount = count
		elseif lastCount == count then
			lastCount = nil
		end

		count = 0
		found = nil
	end

	local function startLine(p: number) -- 3 equivalent calls inferred from this helper
		if p ~= lastValue then
			lastValue = p
			lastCount = nil
			count = 0
			currentPos = -1
			found = nil
		end
	end

	return {
		addBacktick = function(p: number, pos: number)
			startLine(p) -- inferred equivalent call
			if pos ~= currentPos + 1 then
				finishRun() -- inferred equivalent call
			end

			count += 1
			currentPos = pos
		end,

		isInside = function(p: number): boolean
			startLine(p) -- inferred equivalent call
			finishRun() -- inferred equivalent call

			return lastCount ~= nil
		end,

		isInsideClosed = function(p: number, pos: number)
			startLine(p) -- inferred equivalent call
			finishRun() -- inferred equivalent call
			if lastCount == nil then
				return false
			end

			if found == nil then
				found = false
				local start = string.find(text, "\n", pos, true) or #text + 1
				for match in string.gmatch(string.sub(text, pos, start - 1), "`+") do
					if #match == lastCount then
						found = true
						break
					end
				end
			end

			return found
		end,
	}
end

local list = {
	{ "TABLE_ROW", "^[ \t]*|?" },
}

local function getTableRowCells(text: string)
	local text2 = string.match(text, "^%s*(.-)%s*$") or ""
	text2 = string.gsub(text2, "^|", "")
	text2 = string.gsub(text2, "|$", "")
	text2 = string.gsub(text2, "\\|", "")

	local tableRowCells = {}
	for tableRowCell in string.gmatch(text2 .. "|", "([^|]*)|") do
		insert(tableRowCells, tableRowCell)
	end

	return tableRowCells
end

local function isDelimiterRow(text: string): boolean
	if not string.find(text, "|", 1, true) then
		return false
	end

	for _, text2 in getTableRowCells(text) do
		if not string.match(text2, "^%s*:?%-+:?%s*$") then
			return false
		end
	end

	return true
end

local patterns = {
	"^ ? ? ?##?#?#?#?#?[ \t]",
	"^ ? ? ?##?#?#?#?#?$",
	"^ ? ? ?%-[ \t]*%-[ \t]*%-[ \t]*[%- \t]*$",
	"^ ? ? ?%*[ \t]*%*[ \t]*%*[ \t]*[%* \t]*$",
	"^ ? ? ?_[ \t]*_[ \t]*_[ \t]*[_ \t]*$",
	"^%s*[%*%-] ",
	"^%s*```",
	"^%s*~~~",
	"^%s*>",
	"^%s*[0-9]+%.[ \t]",
	"^%s*[A-Za-z]%.[ \t]",
}

local function startsOtherBlock(text: string): boolean -- 2 equivalent calls inferred from this helper
	for _, pattern in patterns do
		if string.find(text, pattern) then
			return true
		end
	end

	return false
end

local function couldBecomeDelimiterRow(text: string, len: number): boolean -- 1 equivalent call inferred from this helper
	return string.find(text, "^[%s|:%-]*$") ~= nil and len >= #getTableRowCells(text)
end

local function isTableRow(text: string, position: number, flag: boolean, flag2: boolean)
	local start = string.find(text, "\n", position, true)
	local text2 = string.sub(text, position, if start then start - 1 else #text)

	if flag then
		return string.find(text2, "%S") ~= nil and (isDelimiterRow(text2) or not startsOtherBlock(text2)) -- inferred equivalent call
	elseif not string.find(text2, "|", 1, true) or startsOtherBlock(text2) then -- inferred equivalent call
		return false
	end

	local v = flag2 and string.sub(text2, 1, 1) == "|"
	if not start then
		return v
	end

	local start2 = string.find(text, "\n", start + 1, true)
	local text3 = string.sub(text, start + 1, if start2 then start2 - 1 else #text)
	local len = #getTableRowCells(text2)
	if isDelimiterRow(text3) and #getTableRowCells(text3) == len then
		return true
	end

	return v and not start2 and couldBecomeDelimiterRow(text3, len) -- inferred equivalent call
end

local list2 = {
	{ "BREAK", "^\\\n" },
	{ "ESCAPE", "^\\(%p)" },
}
local list3 = {
	{ "IMAGE", "^!%[([^%]]+)%]%(([^%)]+)%)" },
}
local list4 = {
	{ "OPEN_CLOSE", "^<([%w-]+)%s?([^>]*)/>" },
	{ "CLOSE", "^</([%w-]+)%s?([^>]*)>" },
	{ "OPEN", "^<([%w-]+)%s?([^>]*)>" },
}
local list5 = {
	{ "BOLD_2", "^%*%*" },
	{ "BOLD", "^%*" },
}
local list6 = {
	{ "ITALIC_2", "^__" },
	{ "ITALIC", "^_" },
}
local list7 = {
	{ "STRIKE", "^~" },
}
local list8 = {
	{ "INLINE_CODE", "^`" },
}

local byKind = {
	["\\"] = list2,
	["!"] = list3,
	["<"] = list4,
	["*"] = list5,
	_ = list6,
	["~"] = list7,
	["`"] = list8,
}

local v = {
	["\n"] = {
		{ "LINE_BREAK", "^\n", 1 },
		{ "HEADING", "^ ? ? ?(##?#?#?#?#?)[ \t]+", 1 },
		{ "HEADING", "^ ? ? ?(##?#?#?#?#?)\n", 1 },
		{ "DIVIDER", "^ ? ? ?%-[ \t]*%-[ \t]*%-[ \t]*[%- \t]*\n", 1 },
		{ "DIVIDER", "^ ? ? ?%*[ \t]*%*[ \t]*%*[ \t]*[%* \t]*\n", 1 },
		{ "DIVIDER", "^ ? ? ?_[ \t]*_[ \t]*_[ \t]*[_ \t]*\n", 1 },
		{ "BULLET_LIST_ITEM", "^(%s*)(%* )" },
		{ "BULLET_LIST_ITEM_2", "^(%s*)(- )" },
		{ "CODE_BLOCK", "^```[ \t]*([^\n]*)[ \t]*\n(.-)```" },
		{ "CODE_BLOCK", "^```[ \t]*([^\n]*)[ \t]*\n(.+)$" },
		{ "CODE_BLOCK", "^~~~[ \t]*([^\n]*)[ \t]*\n(.-)~~~" },
		{ "CODE_BLOCK", "^~~~[ \t]*([^\n]*)[ \t]*\n(.+)$" },
		{ "QUOTE", "^%s*>" },
		{ "ORDERED_LIST_ITEM", "^(%s*)([0-9]+)%.[ \t]+" },
		{ "ORDERED_LIST_ITEM", "^(%s*)([A-Za-z])%.[ \t]+" },
		{ "TABLE_ROW", "^|" },
	},
	["\\"] = list2,
	["-"] = {
		{ "TABLE_HEADER", "^[-]+" },
	},
	["="] = {
		{ "TABLE_HEADER_2", "^[=]+" },
	},
	["!"] = list3,
	["|"] = {
		{ "TABLE_DIVIDER", "^|" },
	},
	["<"] = list4,
	["*"] = list5,
	_ = list6,
	["~"] = list7,
	["["] = {
		{ "LINK", '^%[([^%]]*)%]%([ \t]*([^\n\t ]+)[ \t]"([^\n]+)"[ \t]*%)' },
		{ "LINK", "^%[([^%]]*)%]%([ \t]*([^\n\t ]+)[ \t]'([^\n]+)'[ \t]*%)" },
		{ "LINK", "^%[([^%]]*)%]%([ \t]*([^\n\t ]+)[ \t]%(([^\n]+)%)[ \t]*%)" },
		{ "LINK", "^%[([^%]]*)%]%([ \t]*%)" },
		{ "LINK", "^%[([^%]]*)%]%([ \t]*<>[ \t]*%)" },
		{ "LINK", "^%[([^%]]*)%]%([ \t]*<([^\n\t]+)>[ \t]*%)" },
		{ "LINK", "^%[([^%]]*)%]%([ \t]*([^\n\t ]+)[ \t]*%)" },
		{ "ACTION", "^%[%[([^%]]+)%]%]" },
	},
	["`"] = list8,
}

local items = { { "LINE_BREAK", "^[ \t\r]+\n", 1 } }
table.move(v["\n"], 1, #v["\n"], #items + 1, items)

local function withoutTableRow(items)
	local result = {}
	for _, item in items do
		if item[1] ~= "TABLE_ROW" then
			insert(result, item)
		end
	end

	return result
end

local result = withoutTableRow(v["\n"])
local result2 = withoutTableRow(items)

local byName = {
	LINK = {
		mapToText = function(p)
			return p.capture and p.capture[1] or ""
		end,
		startToken = "LINK_START",
		endToken = "LINK_END",
		textStartOffset = 1,
	},
}

local list9 = {
	{ "HEADING", "^  ? ?(#+)%s*\n", 1 },
}

local function tokenizeTextSpan(text: string, p: number, flag: boolean, p2)
	local pos = 0
	local lastPos = 0
	local v2 = 0
	local list10 = {}

	local foundName
	local flag2 = false
	local isStreaming = Flags.FFlagMarkdownTables and p2.isStreaming == true
	local inlineCodeTracker = if Flags.FFlagMarkdownTagFallbacks then createInlineCodeTracker(text) else nil

	while pos <= #text do
		local kind = pos == 0 and not flag and "\n" or string.sub(text, pos, pos)

		local flag3 = kind == "\n" and not flag
		local tableRow = Flags.FFlagMarkdownTables and flag3 and isTableRow(
			text,
			pos + 1,
			flag2,
			isStreaming and (pos <= 1 or string.sub(text, pos - 1, pos - 1) == "\n")
		)
		local v3 = Flags.FFlagMarkdownTables and flag3 and not tableRow

		local v4
		if flag then
			v4 = byKind[kind] or {}
		elseif kind == "\n" and foundName == "QUOTE" then
			v4 = if v3 then result2 else items
		elseif tableRow then
			v4 = list
		elseif v3 then
			v4 = result
		else
			v4 = v[kind] or list9
		end
		local flag4 = false
		local foundName2

		local v5 = 0
		if kind == "\n" and not flag then
			v5 = 1
			v2 = pos
		end
		for _, patterns in v4 do
			local pattern = patterns[2]
			local start, finish = string.find(text, pattern, pos + v5)
			if not start or not finish then
				continue
			end

			local text2 = string.sub(text, start, finish)
			local name = patterns[1]

			local difference = #text2 - (patterns[3] or 0)
			local characterContext

			if not flag then
				local _, finish2 = string.find(text2, "\n[^\n]*$")
				if finish2 then
					v2 = finish2 + start
				end
			end

			local v6 = Flags.FFlagMarkdownTables and foundName == "TABLE_ROW" and text2 == "\\|"
			if
				name == "ESCAPE"
				and not v6
				and (if inlineCodeTracker then inlineCodeTracker.isInside(v2) else Utils.isInsideInlineCode(list10, v2))
			then
				continue
			elseif not inlineCodeTracker or not nameSet[name] or not inlineCodeTracker.isInsideClosed(v2, pos) then
				if Constants.STYLED_TEXT[name] then
					characterContext = Utils.getCharacterContext(text, pos, v5 + difference)
				end

				local list11 = { string.match(text, pattern, pos + v5) }

				if not flag or kind ~= "<" or not (#list11 > 0) or p2.inlineTags[list11[1]] then
					if pos ~= lastPos then
						insert(list10, {
							name = "TEXT",
							text = string.sub(text, lastPos, pos - 1),
							offset = lastPos + p,
						})
					end

					local isBlock = not flag and kind == "\n"
					if isBlock then
						foundName = name
					end
					insert(list10, {
						name = name,
						text = text2,
						capture = if #list11 > 0 then list11 else nil,
						isBlock = isBlock,
						offset = pos + p,
						context = characterContext,
					})

					if inlineCodeTracker and name == "INLINE_CODE" then
						inlineCodeTracker.addBacktick(v2, pos)
					end

					pos += v5 + difference
					lastPos = pos
					flag4 = true
					foundName2 = name
					break
				end
			end
		end
		if not flag4 then
			pos += 1
		end

		if Flags.FFlagMarkdownTables and flag3 then
			flag2 = foundName2 == "TABLE_ROW"
		end
	end

	if pos ~= lastPos then
		insert(list10, {
			name = "TEXT",
			text = string.sub(text, lastPos, pos - 1),
			offset = lastPos + p,
		})
	end

	return PostProcessTokens(list10)
end

local function tokenize(text: string, p)
	local result = tokenizeTextSpan(text, 0, false, p)

	local result3 = {}
	for _, v in result do
		local entry = byName[v.name]
		if entry then
			local list = {
				{
					name = entry.startToken,
					offset = v.offset,
					text = string.sub(text, v.offset, v.offset + entry.textStartOffset - 1),
					capture = v.capture,
				},
			}

			local text2 = entry.mapToText(v)

			local result4 = tokenizeTextSpan(text2, v.offset + entry.textStartOffset, true, p)
			table.move(result4, 1, #result4, 2, list)

			local offset = v.offset + entry.textStartOffset + #text2
			insert(list, {
				name = entry.endToken,
				offset = offset,
				text = string.sub(text, offset, v.offset + #v.text - 1),
			})

			table.move(list, 1, #list, #result3 + 1, result3)
		else
			insert(result3, v)
		end
	end

	return result3
end

return tokenize