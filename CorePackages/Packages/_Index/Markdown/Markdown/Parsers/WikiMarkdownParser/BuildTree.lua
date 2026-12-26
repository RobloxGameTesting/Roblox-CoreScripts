local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local Constants = require(script.Parent.Parent.Constants)
local LISTS = Constants.LISTS
local STYLED_TEXT = Constants.STYLED_TEXT
local DIVIDERS = Constants.DIVIDERS

local insert = table.insert

local NodeType = require(Markdown.Enums.NodeType)
local getNodeType = require(script.Parent.Parent.getNodeType)
local isNodeBlock = require(script.Parent.Parent.isNodeBlock)

local functions = {}

function functions.buildTree(list, p)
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
		elseif item.name == "INLINE_CODE" and item.capture then
			insert(item2.children, {
				name = "STYLED_TEXT",
				attributes = { style = "INLINE_CODE" },
				children = {
					{
						name = "TEXT",
						text = item.capture[1],
						children = {},
						offset = item.offset,
						type = getNodeType("TEXT", p),
					},
				},
				offset = item.offset,
				type = getNodeType("STYLED_TEXT", p),
			})
		elseif STYLED_TEXT[item.name] then
			local child = functions.closeNode(list2, function(node): boolean
				if node.name == "STYLED_TEXT" and node.attributes and node.attributes.style then
					assert(
						node.attributes.style == item.name,
						`Can't put {item.name} at {item.offset} inside {node.attributes.style} at {node.offset}`
					)

					return true
				end
				return false
			end)
			if not child then
				insert(list2, {
					name = "STYLED_TEXT",
					attributes = { style = item.name },
					children = {},
					offset = item.offset,
					type = getNodeType("STYLED_TEXT", p),
				})
			end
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
		elseif item.isBlock then
			functions.closeNode(list2, function(p)
				return isNodeBlock(p)
			end)
			local attributes = {}

			if item.name == "HEADING" and item.capture then
				attributes.depth = #item.capture[1]
			end

			local list3 = if DIVIDERS[item.name] then list2[#list2].children else list2
			insert(list3, {
				name = item.name,
				children = {},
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
		elseif item.name == "LINK" and item.capture then
			local offset = string.find(item.text, item.capture[1], 1, true)
			insert(item2.children, {
				name = "LINK",
				text = item.capture[1],
				url = item.capture[2],
				offset = item.offset,
				children = {
					{
						name = "TEXT",
						text = item.capture[1],
						offset = offset or item.offset,
						children = {},
						type = getNodeType("TEXT", p),
					},
				},
				type = getNodeType("LINK", p),
			})
		elseif item.name == "IMAGE" and item.capture then
			insert(item2.children, {
				name = item.name,
				text = item.capture[1],
				url = item.capture[2],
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