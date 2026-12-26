local Markdown = script:FindFirstAncestor("Markdown")
local Types = require(Markdown.Types)
local Flags = require(Markdown.Parent.MarkdownCore).Flags
local NodeType = require(Markdown.Enums.NodeType)
local TableAlignment = require(Markdown.Enums.TableAlignment)

local insert = table.insert

local Constants = require(script.Parent.Parent.Constants)
local CONTAINERS = Constants.CONTAINERS
local INLINE_TEXT = Constants.INLINE_TEXT
local PLAIN_TEXT = Constants.PLAIN_TEXT
local STYLED_TEXT = Constants.STYLED_TEXT

local getNodeType = require(script.Parent.Parent.getNodeType)
local isNodeBlock = require(script.Parent.Parent.isNodeBlock)

local functions = {}

local function trimLeadingWhitespace(items, flag: boolean)
	local result = {}
	local v = flag
	for _, item in items do
		if v and item.name == "TEXT" and item.text then
			item.text = item.text:gsub("^[ \t]+", "")
			if #item.text == 0 then
				continue
			end
		end
		v = item.name == "BREAK" and item.text ~= nil and string.sub(item.text, -1) == "\n"
		insert(result, item)
	end
	return result
end

local function makeContentInline(child, p)
	if child.name == "TAG" then
		child.type = NodeType.InlineSpan
	elseif child.name == "DIVIDER" then
		child.name = "BREAK"
		child.type = getNodeType("BREAK", p)
	end

	for _, child2 in child.children do
		makeContentInline(child2, p)
	end
end

function functions.postProcessTree(data, p)
	local list = {}
	local sum = 1
	local children = data.children
	local isInlineSpan = data.name == "TAG"
		and (p.inlineTags[data.text] or Flags.FFlagMarkdownTagFallbacks and data.type == NodeType.InlineSpan)

	local v = CONTAINERS[data.name] and not isInlineSpan
	local isTextBlock = Flags.FFlagMarkdownTagFallbacks
		and (data.type == NodeType.TextBlock or data.type == NodeType.InlineSpan)

	while sum <= #children do
		local child = children[sum]
		if isTextBlock and child.name == "TAG" then
			makeContentInline(child, p)
		end

		local inlineTag = child.name == "TAG" and child.text and p.inlineTags[child.text]
		if (INLINE_TEXT[child.name] or inlineTag) and v then
			local paragraph, v2 = functions.buildParagraph(children, sum, p)
			assert(paragraph > 0, "Did not find an inline node when expected")

			if #v2.children > 0 then
				insert(list, v2)
			end
			sum += paragraph
		elseif PLAIN_TEXT[child.name] then
			local mergedTextNodes, v2 = functions.mergeTextNodes(children, sum, nil, p)
			assert(mergedTextNodes > 0, "Did not find a text node when expected")

			if v2.text and #v2.text > 0 then
				insert(list, v2)
			end
			sum += mergedTextNodes
		elseif child.name == "LIST_ITEM" then
			local list2, v2 = functions.buildList(children, sum, p)
			insert(list, v2)
			assert(list2 > 0, "Did not find a list node when expected")
			sum += list2
		elseif child.name == "TABLE_ROW" then
			local tbl, v2 = functions.buildTable(children, sum, p)
			insert(list, v2)
			assert(tbl > 0, "Did not find a table row node when expected")
			sum += tbl
		elseif child.name == "QUOTE" then
			local quote, child2 = functions.buildQuote(children, sum, p)
			insert(list, child2)
			assert(quote > 0, "Did not find a quote node when expected")
			sum += quote
		elseif child.name == "LINE_BREAK" then
			sum += 1
		else
			child.children = functions.postProcessTree(child, p)
			insert(list, child)
			sum += 1
		end
	end
	if isNodeBlock(data) then
		list = trimLeadingWhitespace(list, false)

		local item = list[1]
		if item and item.text then
			item.text = item.text:gsub("^%s+", "")
		end
		local item2 = list[#list]
		if item2 and item2.text then
			item2.text = item2.text:gsub("%s+$", "")
		end
	end

	return list
end

function functions.buildParagraph(children, sum: number, p, flag: boolean?)
	local children2 = {}
	local sum2 = 0
	local currentSum = sum
	while currentSum <= #children do
		local child = children[currentSum]
		local inlineTag = child.name == "TAG" and child.text and p.inlineTags[child.text]
		local v = INLINE_TEXT[child.name] or inlineTag

		if PLAIN_TEXT[child.name] then
			local mergedTextNodes, child2 = functions.mergeTextNodes(children, currentSum, flag, p)

			if child2.text and #child2.text > 0 then
				insert(children2, child2)
			end
			assert(mergedTextNodes > 0, "Did not find a rich text node when expected")
			sum2 += mergedTextNodes
			currentSum += mergedTextNodes
		elseif child.name == "STYLED_TEXT" then
			local _, v2 = functions.buildParagraph(child.children, 1, p, true)
			if child.attributes and child.attributes.style == "INLINE_CODE" then
				child.children = functions.applyCodeSpanRules(v2.children)
			else
				child.children = trimLeadingWhitespace(v2.children, false)
			end
			insert(children2, child)
			sum2 += 1
			currentSum += 1
		elseif v then
			if Flags.FFlagMarkdownTagFallbacks and child.name == "TAG" then
				makeContentInline(child, p)
			end

			insert(children2, child)
			sum2 += 1
			currentSum += 1
		else
			break
		end
	end

	if not flag then
		local child = children[sum - 1]
		children2 = trimLeadingWhitespace(children2, not (child and child.name == "TAG"))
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
		local mergedTextNodes, v2 = functions.mergeTextNodes(node.children, 1, nil, p)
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

local function isEmptyQuoteLine(children): boolean
	for _, child in children do
		if child.name ~= "TEXT" or child.text and #child.text > 0 then
			return false
		end
	end
	return true
end

function functions.buildQuote(children, sum: number, p)
	local count = 0
	local list = {}
	local currentSum = sum
	while currentSum <= #children and children[currentSum].name == "QUOTE" do
		local node = children[currentSum]
		insert(list, { node = node, children = functions.postProcessTree(node, p) })
		count += 1
		currentSum += 1
	end

	local index, count2 = 1, #list
	while index <= count2 and isEmptyQuoteLine(list[index].children) do
		index += 1
	end
	while index <= count2 and isEmptyQuoteLine(list[count2].children) do
		count2 -= 1
	end

	local children2 = {}
	for i = index, count2 do
		local item = list[i]
		if i > index then
			insert(children2, {
				name = "BREAK",
				children = {},
				offset = item.node.offset,
				type = getNodeType("BREAK", p),
			})
		end
		for _, child in item.children do
			if child.name ~= "TEXT" or child.text ~= "" then
				insert(children2, child)
			end
		end
	end

	local child = children[sum]
	child.children = children2
	return count, child
end

local function buildTableCellsLegacy(child, p)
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

local function buildTableLegacy(children, sum: number, p)
	local count = 0
	local children2 = {}
	for i = sum, #children do
		local child = children[i]
		if child.name ~= "TABLE_ROW" then
			break
		end
		local tableCellsLegacy = buildTableCellsLegacy(child, p)

		if tableCellsLegacy then
			child.children = tableCellsLegacy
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

local function getDelimiterAlignment(tableCell)
	local text = ""
	for _, child in tableCell.children do
		text ..= child.text or ""
	end

	local text2 = string.match(text, "^%s*(.-)%s*$") or ""
	local flag = string.sub(text2, 1, 1) == ":"
	local flag2 = string.sub(text2, -1) == ":"

	if flag and flag2 then
		return TableAlignment.Center
	elseif flag2 then
		return TableAlignment.Right
	elseif flag then
		return TableAlignment.Left
	end

	return nil
end

function functions.buildTable(children, sum: number, p)
	if not Flags.FFlagMarkdownTables then
		return buildTableLegacy(children, sum, p)
	end

	local count = 0
	local children2 = {}
	local delimiterAlignments = {}

	for i = sum, #children do
		local child = children[i]
		if child.name ~= "TABLE_ROW" then
			break
		end

		local tableCells, v = functions.buildTableCells(child, p)
		local flag = count == 1
		if v and flag then
			children2[1].name = "TABLE_HEADER"
			for k, tableCell in tableCells do
				delimiterAlignments[k] = getDelimiterAlignment(tableCell)
			end
		else
			child.children = tableCells
			insert(children2, child)
		end

		count += 1
	end

	if children2[1] then
		local len = #children2[1].children
		for _, child in children2 do
			for _ = #child.children + 1, len do
				insert(child.children, functions.buildTableCell({}, child, p))
			end

			for _ = len + 1, #child.children do
				table.remove(child.children)
			end

			for k, child2 in child.children do
				local alignment = delimiterAlignments[k]
				if alignment then
					child2.attributes = { alignment = alignment }
				end
			end
		end
	end

	return count, {
		name = "TABLE",
		children = children2,
		offset = children[sum].offset,
		type = getNodeType("TABLE", p),
	}
end

local function isDividerCell(tableCell): boolean
	local text = ""
	for _, child in tableCell.children do
		if child.name ~= "TEXT" then
			return false
		end
		text ..= child.text or ""
	end

	return text:match("^%s*:?%-+:?%s*$") ~= nil
end

local function hasContent(children): boolean
	for _, child in children do
		if child.name ~= "TEXT" or child.text and child.text:find("%S") then
			return true
		end
	end

	return false
end

function functions.buildTableCell(children, child, p)
	local tableCell = {
		name = "TABLE_CELL",
		children = children,
		offset = if children[1] then children[1].offset else child.offset,
		type = getNodeType("TABLE_CELL", p),
	}
	tableCell.children = functions.postProcessTree(tableCell, p)

	return tableCell
end

function functions.buildTableCells(child, p)
	local tableCells = {}
	local children = {}
	local dividerCell = true

	for i = 1, #child.children do
		local child2 = child.children[i]
		if child2.name == "TABLE_DIVIDER" then
			local tableCell = functions.buildTableCell(children, child, p)
			insert(tableCells, tableCell)
			dividerCell = dividerCell and isDividerCell(tableCell)
			children = {}
		else
			insert(children, child2)
		end
	end

	if hasContent(children) then
		local tableCell = functions.buildTableCell(children, child, p)
		insert(tableCells, tableCell)
		dividerCell = dividerCell and isDividerCell(tableCell)
	end

	return tableCells, dividerCell and #tableCells > 0
end

function functions.mergeTextNodes(children, start: number, flag: boolean?, p)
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

	if not flag then
		text = text:gsub("^\n*(.-)\n*$", "%1")
	end

	return count, {
		name = "TEXT",
		text = text,
		children = {},
		offset = children[start].offset,
		type = getNodeType("TEXT", p),
	}
end

function functions.applyCodeSpanRules(children)
	local foundChild
	local foundChild2
	local flag = false

	for _, child in children do
		if child.text and #child.text > 0 then
			if foundChild == nil then
				foundChild = child
			end
			foundChild2 = child

			if child.text:find("[^\n ]") then
				flag = true
			end
		end
	end

	if foundChild == nil or foundChild2 == nil then
		return children
	end

	local text = (foundChild.text or ""):gsub("\n", " ")
	local text2 = (foundChild2.text or ""):gsub("\n", " ")

	if text:sub(1, 1) == " " and text2:sub(-1, -1) == " " and flag then
		if foundChild == foundChild2 then
			text = text:sub(2, -2)
			text2 = text
		else
			text = text:sub(2)
			text2 = text2:sub(1, -2)
		end
	end

	foundChild.text = text
	foundChild2.text = text2

	return children
end

return functions.postProcessTree