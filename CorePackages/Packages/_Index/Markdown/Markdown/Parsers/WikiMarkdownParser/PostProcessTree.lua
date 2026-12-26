local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)

local insert = table.insert

local Constants = require(script.Parent.Parent.Constants)
local CONTAINERS = Constants.CONTAINERS
local INLINE_TEXT = Constants.INLINE_TEXT
local PLAIN_TEXT = Constants.PLAIN_TEXT
local STYLED_TEXT = Constants.STYLED_TEXT

local getNodeType = require(script.Parent.Parent.getNodeType)
local isNodeBlock = require(script.Parent.Parent.isNodeBlock)

local functions = {}

function functions.postProcessTree(data, p)
	local result = {}
	local sum = 1
	local children = data.children
	local inlineTag = data.name == "TAG" and p.inlineTags[data.text]
	local v = CONTAINERS[data.name] and not inlineTag
	while sum <= #children do
		local child = children[sum]
		local inlineTag2 = child.name == "TAG" and child.text and p.inlineTags[child.text]
		if (INLINE_TEXT[child.name] or inlineTag2) and v then
			local paragraph, v2 = functions.buildParagraph(children, sum, p)
			assert(paragraph > 0, "Did not find an inline node when expected")

			if #v2.children > 0 then
				insert(result, v2)
			end
			sum += paragraph
		elseif PLAIN_TEXT[child.name] then
			local mergedTextNodes, v2 = functions.mergeTextNodes(children, sum, p)
			assert(mergedTextNodes > 0, "Did not find a text node when expected")

			if v2.text and #v2.text > 0 then
				insert(result, v2)
			end
			sum += mergedTextNodes
		elseif child.name == "LIST_ITEM" then
			local list, v2 = functions.buildList(children, sum, p)
			insert(result, v2)
			assert(list > 0, "Did not find a list node when expected")
			sum += list
		elseif child.name == "TABLE_ROW" then
			local tbl, v2 = functions.buildTable(children, sum, p)
			insert(result, v2)
			assert(tbl > 0, "Did not find a table row node when expected")
			sum += tbl
		elseif child.name == "LINE_BREAK" then
			sum += 1
		else
			child.children = functions.postProcessTree(child, p)
			insert(result, child)
			sum += 1
		end
	end
	if isNodeBlock(data) then
		local entry = result[1]
		if entry and entry.text then
			entry.text = entry.text:gsub("^%s+", "")
		end
		local entry2 = result[#result]
		if entry2 and entry2.text then
			entry2.text = entry2.text:gsub("%s+$", "")
		end
	end
	return result
end

function functions.buildParagraph(children, sum: number, p)
	local children2 = {}
	local sum2 = 0
	local currentSum = sum
	while currentSum <= #children do
		local child = children[currentSum]
		local inlineTag = child.name == "TAG" and child.text and p.inlineTags[child.text]
		local v = INLINE_TEXT[child.name] or inlineTag

		if PLAIN_TEXT[child.name] then
			local mergedTextNodes, child2 = functions.mergeTextNodes(children, currentSum, p)

			if child2.text and #child2.text > 0 then
				insert(children2, child2)
			end
			assert(mergedTextNodes > 0, "Did not find a rich text node when expected")
			sum2 += mergedTextNodes
			currentSum += mergedTextNodes
		elseif v then
			insert(children2, child)
			sum2 += 1
			currentSum += 1
		else
			break
		end
	end

	return sum2, {
		name = "PARAGRAPH",
		children = children2,
		offset = children[sum].offset,
		type = getNodeType("PARAGRAPH", p),
	}
end

function functions.outputRichText(node, p)
	local v = if node.attributes then STYLED_TEXT[node.attributes.style] else nil
	if v then
		local mergedTextNodes, v2 = functions.mergeTextNodes(node.children, 1, p)
		assert(mergedTextNodes == #node.children, `Found non-inline content inside inline element at {node.offset}`)
		return `<{v}>{v2.text}</{v}>`
	elseif node.text then
		return node.text
	end
	assert(false, `No text for node at {node.offset}`)
end

function functions.buildList(children, sum: number, p)
	local sum2 = 0
	local child = children[sum]
	local depth = child.attributes.depth
	local children2 = {}
	local currentSum = sum
	while currentSum <= #children do
		local child2 = children[currentSum]
		if child2.name ~= "LIST_ITEM" then
			break
		end
		if child2.attributes.depth == depth then
			child2.children = functions.postProcessTree(child2, p)
			insert(children2, child2)
			sum2 += 1
			currentSum += 1
		elseif depth < child2.attributes.depth then
			local list, child3 = functions.buildList(children, currentSum, p)
			insert(children2, child3)
			assert(list > 0, "Did not find a list node when expected")
			currentSum += list
			sum2 += list
		else
			break
		end
	end

	return sum2, {
		name = "LIST",
		attributes = { depth = depth },
		children = children2,
		offset = children[sum].offset,
		type = getNodeType("LIST", p),
	}
end

function functions.buildTable(children, sum: number, p)
	local count = 0
	local children2 = {}
	for i = sum, #children do
		local child = children[i]
		if child.name ~= "TABLE_ROW" then
			break
		end
		local tableCells = functions.buildTableCells(child, p)

		if tableCells then
			child.children = tableCells
			insert(children2, child)
		elseif #children2 > 0 then
			children2[#children2].name = "TABLE_HEADER"
		end
		count += 1
	end

	return count, {
		name = "TABLE",
		children = children2,
		offset = children[sum].offset,
		type = getNodeType("TABLE", p),
	}
end

function functions.buildTableCells(child, p)
	local states = {}
	local children = {}
	local v = true
	local child2 = child.children[1]
	for i = 1, #child.children do
		local child3 = child.children[i]
		if child3.name == "TABLE_DIVIDER" then
			local state = {
				name = "TABLE_CELL",
				children = children,
				offset = if children[1] then children[1].offset else child.offset,
				type = getNodeType("TABLE_CELL", p),
			}
			state.children = functions.postProcessTree(state, p)
			insert(states, state)

			local v2 = child2.text and child2.text:match("^[ \t-=]+$") ~= nil
			v = v and v2 or false
			children = {}
		else
			insert(children, child3)
		end
	end

	if v then
		return nil
	end
	return states
end

function functions.mergeTextNodes(children, start: number, p)
	local text = ""
	local count = 0
	for i = start, #children do
		local child = children[i]
		if not PLAIN_TEXT[child.name] then
			break
		end
		text ..= child.text
		count += 1
	end

	text = text:gsub("^\n*(.-)\n*$", "%1")

	return count, {
		name = "TEXT",
		text = text,
		children = {},
		offset = children[start].offset,
		type = getNodeType("TEXT", p),
	}
end

return functions.postProcessTree