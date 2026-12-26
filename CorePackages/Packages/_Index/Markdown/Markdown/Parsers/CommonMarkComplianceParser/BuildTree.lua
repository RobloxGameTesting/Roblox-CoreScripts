local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local Constants = require(script.Parent.Parent.Constants)
local LISTS = Constants.LISTS
local STYLED_TEXT = Constants.STYLED_TEXT
local DIVIDERS = Constants.DIVIDERS

local NodeType = require(Markdown.Enums.NodeType)
local getNodeType = require(script.Parent.Parent.getNodeType)
local isNodeBlock = require(script.Parent.Parent.isNodeBlock)
local Flags = require(Markdown.Parent.MarkdownCore).Flags

local insert = table.insert

local set = {
	area = true,
	base = true,
	br = true,
	col = true,
	embed = true,
	hr = true,
	img = true,
	input = true,
	link = true,
	meta = true,
	source = true,
	track = true,
	wbr = true,
}

local set2 = { Button = true }

local functions = {}

local function createTextNode(item, p)
	return {
		name = "TEXT",
		text = item.text,
		children = {},
		offset = item.offset,
		type = getNodeType("TEXT", p),
	}
end

local function createHorizontalRuleNode(item, item2, p)
	local isRoot = item2.type == NodeType.Root or item2.type == NodeType.Block and item2.name ~= "TABLE_ROW"
	local name = isRoot and "DIVIDER" or "BREAK"
	return {
		name = name,
		children = {},
		offset = item.offset,
		type = getNodeType(name, p),
	}
end

local function isLineStartAfter(token, flag: boolean): boolean
	if token.isBlock then
		return true
	elseif token.name ~= "TEXT" then
		return false
	end

	local text = string.match(token.text, "\n([^\n]*)$")
	if text then
		return string.find(text, "^[ \t]*$") ~= nil
	end

	return flag and string.find(token.text, "^[ \t]*$") ~= nil
end

local function isWellFormedOpenTag(text: string): boolean
	local text2 = string.match(text, "^<%a[%w%-]*(.-)>$")

	while text2 and string.find(text2, "%S") do
		local text3 = string.match(text2, "^%s+[%a_:][%w_%.:%-]*(.*)$")
		if not text3 then
			return false
		end

		text2 = string.match(text3, '^%s*=%s*"[^"]*"(.*)$')
			or string.match(text3, "^%s*=%s*'[^']*'(.*)$")
			or string.match(text3, "^%s*=%s*[^%s\"'=<>`]+(.*)$")
			or text3
	end

	return text2 ~= nil
end

local function mayCloseLaterInStream(token, startsLine: boolean, p) -- 1 equivalent call inferred from this helper
	local key = token.capture[1]

	return not set2[key] and (p.inlineTags[key] == true or startsLine) and isWellFormedOpenTag(token.text)
end

local function findUnpairedTags(tokens, p)
	local tokenSet = {}
	local list = {}
	local v = true
	local flag = false
	local limit = 1

	local function closeOpenTagsFrom(limit: number) -- 4 equivalent calls inferred from this helper
		for i = #list, limit, -1 do
			tokenSet[list[i].token] = true
			list[i] = nil
		end
	end

	for _, token in tokens do
		local startsLine = v
		v = isLineStartAfter(token, v)

		if token.isBlock then
			if flag then
				closeOpenTagsFrom(limit) -- inferred equivalent call
			end

			for k, item in list do
				if p.inlineTags[item.tag] then
					closeOpenTagsFrom(k) -- inferred equivalent call
					break
				end
			end

			flag = token.name == "TABLE_ROW"
			limit = if flag then #list + 1 else 1
		elseif flag and token.name == "TABLE_DIVIDER" then
			closeOpenTagsFrom(limit) -- inferred equivalent call
		end

		if not token.capture then
			continue
		end

		local tag = token.capture[1]
		if token.name == "OPEN" and not set[tag] then
			insert(list, {
				token = token,
				tag = tag,
				startsLine = startsLine,
			})
		elseif token.name == "CLOSE" then
			local foundIndex
			for i = #list, limit, -1 do
				if list[i].tag == tag then
					foundIndex = i
					break
				end
			end

			if foundIndex then
				closeOpenTagsFrom(foundIndex + 1) -- inferred equivalent call
				list[foundIndex] = nil
			else
				tokenSet[token] = true
			end
		end
	end

	for _, item in list do
		if not p.isStreaming or not mayCloseLaterInStream(item.token, item.startsLine, p) then -- inferred equivalent call
			tokenSet[item.token] = true
		end
	end

	return tokenSet
end

function functions.buildTree(list, p)
	local unpairedTags = if Flags.FFlagMarkdownTagFallbacks then findUnpairedTags(list, p) else {}
	local tree = {
		name = "ROOT",
		children = {},
		offset = 1,
		type = NodeType.Root,
	}
	local list2 = { tree }
	local i = 1

	while i <= #list do
		local item = list[i]
		local item2 = list2[#list2]
		if item.name == "CODE_BLOCK" and item.capture then
			local text = string.gsub(item.capture[2], "^%s*(.-)%s*$", "%1")
			insert(item2.children, {
				name = "CODE_BLOCK",
				text = text,
				children = {},
				attributes = { language = item.capture[1] },
				offset = item.offset,
				type = getNodeType("CODE_BLOCK", p),
			})
		elseif item.name == "EMPHASIS_START" then
			local text = item.text
			insert(list2, {
				name = "STYLED_TEXT",
				attributes = { style = text },
				children = {},
				offset = item.offset,
				type = getNodeType("STYLED_TEXT", p),
			})
		elseif item.name == "EMPHASIS_END" then
			functions.closeNode(list2, function(p)
				return p.name == "STYLED_TEXT"
			end)
		elseif
			Flags.FFlagMarkdownTagFallbacks
			and unpairedTags[item]
			and item.name == "OPEN"
			and item.capture
			and set2[item.capture[1]]
		then
			local text = item.capture[2]
			insert(item2.children, {
				name = "TAG",
				text = item.capture[1],
				attributes = if text then functions.parseXmlAttributes(text) else {},
				children = {},
				offset = item.offset,
				type = NodeType.Block,
			})
		elseif STYLED_TEXT[item.name] or Flags.FFlagMarkdownTagFallbacks and unpairedTags[item] then
			insert(item2.children, createTextNode(item, p))
		elseif LISTS[item.name] and item.capture then
			functions.closeNode(list2, function(p)
				return isNodeBlock(p)
			end)
			insert(list2, {
				name = "LIST_ITEM",
				children = {},
				attributes = {
					depth = #item.capture[1],
					prefix = item.capture[2],
				},
				offset = item.offset,
				type = getNodeType("LIST_ITEM", p),
			})
		elseif item.name == "HEADING" and not item.isBlock then
			local child = functions.closeNode(list2, function(p)
				return p.name == "HEADING"
			end)

			if not child then
				insert(item2.children, createTextNode(item, p))
			end
		elseif item.isBlock then
			functions.closeNode(list2, function(p)
				return isNodeBlock(p)
			end)

			local list3 = if DIVIDERS[item.name] then list2[#list2].children else list2
			local attributes = {}
			local children = {}

			if item.name == "HEADING" and item.capture then
				attributes.depth = #item.capture[1]
			end

			insert(list3, {
				name = item.name,
				children = children,
				attributes = attributes,
				offset = item.offset,
				type = getNodeType(item.name, p),
			})
		elseif item.name == "ESCAPE" and item.capture then
			insert(item2.children, {
				name = "TEXT",
				text = item.capture[1],
				offset = item.offset,
				children = {},
				type = getNodeType("TEXT", p),
			})
		elseif item.name == "LINK_START" and item.capture then
			insert(list2, {
				text = item.capture[1],
				name = "LINK",
				attributes = {
					url = item.capture[2],
					title = item.capture[3],
				},
				children = {},
				offset = item.offset,
				type = getNodeType("LINK", p),
			})
		elseif item.name == "LINK_END" then
			functions.closeNode(list2, function(p)
				return p.name == "LINK"
			end)
		elseif item.name == "IMAGE" and item.capture then
			insert(item2.children, {
				name = item.name,
				text = item.capture[1],
				attributes = {
					url = item.capture[2],
					title = item.capture[3],
				},
				offset = item.offset,
				children = {},
				type = getNodeType("IMAGE", p),
			})
		elseif item.name == "OPEN_CLOSE" and item.capture then
			local text = item.capture[1]
			local text2 = item.capture[2]
			if item.capture and text == "br" then
				insert(item2.children, {
					name = "BREAK",
					children = {},
					offset = item.offset,
					type = getNodeType("BREAK", p),
				})
			elseif Flags.FFlagMarkdownTagFallbacks and text == "hr" then
				insert(item2.children, createHorizontalRuleNode(item, item2, p))
			else
				insert(item2.children, {
					name = "TAG",
					text = text,
					attributes = if text2 then functions.parseXmlAttributes(text2) else {},
					children = {},
					offset = item.offset,
					type = if p.inlineTags[text] then NodeType.InlineSpan else NodeType.Block,
				})
			end
		elseif item.name == "OPEN" and item.capture then
			local text = item.capture[1]
			local text2 = item.capture[2]

			if item.capture and text == "br" then
				insert(item2.children, {
					name = "BREAK",
					children = {},
					offset = item.offset,
					type = getNodeType("BREAK", p),
				})
			elseif Flags.FFlagMarkdownTagFallbacks and text == "hr" then
				insert(item2.children, createHorizontalRuleNode(item, item2, p))
			elseif Flags.FFlagMarkdownTagFallbacks and set[text] then
				insert(item2.children, {
					name = "TAG",
					text = text,
					attributes = if text2 then functions.parseXmlAttributes(text2) else {},
					children = {},
					offset = item.offset,
					type = if p.inlineTags[text] then NodeType.InlineSpan else NodeType.Block,
				})
			else
				insert(list2, {
					name = "TAG",
					text = text,
					attributes = if text2 then functions.parseXmlAttributes(text2) else {},
					children = {},
					offset = item.offset,
					type = if p.inlineTags[text] then NodeType.InlineSpan else NodeType.Block,
				})
			end
		elseif Flags.FFlagMarkdownTagFallbacks and item.name == "CLOSE" and item.capture then
			local text = item.capture[1]
			local child = functions.closeNode(list2, function(p)
				return p.name == "TAG" and p.text == text
			end)
			if not child then
				insert(item2.children, createTextNode(item, p))
			end
		elseif item.name == "CLOSE" and item.capture then
			local text = item.capture[1]

			local child = functions.closeNode(list2, function(data): boolean
				if data.name == "TAG" then
					assert(
						data.text == text,
						`Found <{data.text}> at {data.offset} when trying to close </{text}> at {item.offset}`
					)

					return true
				end
				return false
			end)
			assert(child, `No open tag exists trying to close </{text}> at {item.offset}`)
		elseif item2.name == "HEADING" then
			local start = string.find(item.text, "\n", 1, true)
			if not start then
				insert(item2.children, {
					name = item.name,
					text = item.text,
					children = {},
					offset = item.offset,
					type = getNodeType(item.name, p),
				})
				i += 1
				continue
			end
			local text = string.sub(item.text, 1, start - 1)
			local text2 = string.sub(item.text, start + 1)
			if string.find(text2, "%S") == nil then
				insert(item2.children, {
					name = item.name,
					text = item.text,
					children = {},
					offset = item.offset,
					type = getNodeType(item.name, p),
				})
				i += 1
				continue
			end

			insert(item2.children, {
				name = item.name,
				text = text,
				children = {},
				offset = item.offset,
				type = getNodeType(item.name, p),
			})

			functions.closeNode(list2, function(p)
				return p.name == "HEADING"
			end)
			insert(list2, {
				name = "PARAGRAPH",
				children = {
					{
						name = "TEXT",
						text = text2,
						children = {},
						offset = item.offset + start + 1,
						type = getNodeType("TEXT", p),
					},
				},
				offset = item.offset,
				type = getNodeType("PARAGRAPH", p),
			})
		else
			insert(item2.children, {
				name = item.name,
				text = item.text,
				children = {},
				offset = item.offset,
				type = getNodeType(item.name, p),
			})
		end
		i += 1
	end

	functions.closeNode(list2, function(p)
		return isNodeBlock(p)
	end)

	functions.closeNode(list2, function(p)
		return p.name == "ROOT"
	end)
	return tree
end

function functions.closeNode(list, fn)
	local lastNodeIndex = functions.findLastNodeIndex(list, fn)
	if lastNodeIndex then
		local child = list[lastNodeIndex]

		for i = lastNodeIndex + 1, #list do
			insert(child.children, list[i])
		end

		for _ = lastNodeIndex + 1, #list do
			table.remove(list)
		end

		local item = list[lastNodeIndex - 1]
		if item then
			table.remove(list)
			insert(item.children, child)
		end

		return child
	end
	return nil
end

function functions.findLastNodeIndex(list, name): number?
	for i = #list, 1, -1 do
		local item = list[i]

		local v = if typeof(name) == "string" then item.name == name else name(item)
		if v then
			return i
		end
	end
	return nil
end

function functions.parseXmlAttributes(text: string)
	local xmlAttributes = text:gmatch('%s*([A-Za-z0-9_-]+)="([^"]+)"%s*')

	local xmlAttributes2 = {}
	for k, xmlAttribute in xmlAttributes do
		xmlAttributes2[k] = xmlAttribute
	end
	return xmlAttributes2
end

return functions.buildTree