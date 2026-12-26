local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local insert = table.insert

local function tokenize(text: string)
	local names = {
		["\n"] = {
			{ "LINE_BREAK", "^\n", "^\n", 1 },
			{ "HEADING", "^[#]+", "^([#]+)" },
			{ "DIVIDER", "^[-]+[ \t]*\n", "^([-]+)[ \t]*\n", 1 },
			{ "DIVIDER", "^[=]+[ \t]*\n", "^([=]+)[ \t]*\n", 1 },
			{ "BULLET_LIST_ITEM", "^%s*%*", "^(%s*)(%*)" },
			{ "BULLET_LIST_ITEM_2", "^%s*-", "^(%s*)(-)" },
			{ "CODE_BLOCK", "^```[%w]*\n.-```", "^```([%w]*)\n(.-)```" },
			{ "CODE_BLOCK", "^```[%w]*\n.+$", "^```([%w]*)\n(.+)$" },
			{ "QUOTE", "^%s*>" },
			{ "ORDERED_LIST_ITEM", "^%s*[0-9]+%.[ \t]+", "^(%s*)([0-9]+)%.[ \t]+" },
			{ "ORDERED_LIST_ITEM", "^%s*[A-Za-z]%.[ \t]+", "^(%s*)([A-Za-z])%.[ \t]+" },
			{ "TABLE_ROW", "^|" },
		},
		["\\"] = {
			{ "ESCAPE", "^\\.", "^\\(.)" },
		},
		["-"] = {
			{ "TABLE_HEADER", "^[-]+" },
		},
		["="] = {
			{ "TABLE_HEADER_2", "^[=]+" },
		},
		["!"] = {
			{ "IMAGE", "^!%[[^%]]+%]%([^%)]+%)", "^!%[([^%]]+)%]%(([^%)]+)%)" },
		},
		["|"] = {
			{ "TABLE_DIVIDER", "^|" },
		},
		["<"] = {
			{ "OPEN_CLOSE", "^<[^>]*/>", "^<([%w-]+)%s?([^>]*)/>" },
			{ "CLOSE", "^</[^>]*>", "^</([%w-]+)%s?([^>]*)>" },
			{ "OPEN", "^<[^>]*>", "^<([%w-]+)%s?([^>]*)>" },
		},
		["*"] = {
			{ "BOLD_2", "^%*%*" },
			{ "BOLD", "^%*" },
		},
		_ = {
			{ "ITALIC_2", "^__" },
			{ "ITALIC", "^_" },
		},
		["~"] = {
			{ "STRIKE", "^~" },
		},
		["["] = {
			{ "LINK", "^%[[^%]]+%]%([^%)]+%)", "^%[([^%]]+)%]%(([^%)]+)%)" },
			{ "ACTION", "^%[%[[^%]]+%]%]", "^%[%[([^%]]+)%]%]" },
		},
		["`"] = {
			{ "INLINE_CODE", "^`[^\n`]*`", "^`([^\n`]*)`" },
			{ "INLINE_CODE", "^`[^\n`]+$", "^`([^\n`]+)$" },
		},
	}
	local offset = 0
	local offset2 = 0
	local result = {}

	while offset <= #text do
		local kind = offset == 0 and "\n" or text:sub(offset, offset)

		local names2 = names[kind]
		local found = false
		if names2 then
			local v = if kind == "\n" then 1 else 0
			local text2 = text:sub(offset + v)
			for _, name in names2 do
				local name2 = name[2]
				local text3 = text2:match(name2)
				if text3 then
					local name3 = name[1]

					local name4 = name[3]

					local name5 = name[4] or 0
					local difference = #text3 - name5
					if offset ~= offset2 then
						insert(result, {
							name = "TEXT",
							text = text:sub(offset2, offset - 1),
							offset = offset2,
						})
					end
					insert(result, {
						name = name3,
						text = text3,
						capture = if name4 then { text2:match(name4) } else nil,
						isBlock = kind == "\n",
						offset = offset,
					})
					offset += v + difference
					offset2 = offset
					found = true
					break
				end
			end
		end
		if not found then
			offset += 1
		end
	end

	if offset ~= offset2 then
		insert(result, {
			name = "TEXT",
			text = text:sub(offset2, offset - 1),
			offset = offset2,
		})
	end
	return result
end

return tokenize