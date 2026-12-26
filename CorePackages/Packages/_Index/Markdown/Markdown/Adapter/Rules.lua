local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local AdapterTypes = require(script.Parent.AdapterTypes)
local Children = require(script.Parent.Children)
local CommonMark = require(parent.CommonMark)
local Engine = require(script.Parent.Engine)
local ListMarkers = require(script.Parent.ListMarkers)
local TableAlignment = require(Markdown.Enums.TableAlignment)
local TableKind = require(script.Parent.Tables.TableKind)
local Types = require(Markdown.Types)

local Alignment = CommonMark.Ext.Gfm.Tables.TableCell.Alignment
local alignments = {
	[Alignment.LEFT] = TableAlignment.Left,
	[Alignment.CENTER] = TableAlignment.Center,
	[Alignment.RIGHT] = TableAlignment.Right,
}

local function optionalAttributes(url: string?, title: string?) -- 2 equivalent calls inferred from this helper
	if url == nil and title == nil then
		return nil
	end
	return { url = url, title = title }
end

local function appendListItems(data, list, object)
	local list2 = data.list
	local out = data.out
	local flag = not list2.tight
	if flag and data.splitParent == nil then
		object:gap("LooseList", list2)
	end
	local splitParent = if flag then data.splitParent else nil
	local bulletPrefix = ListMarkers.bulletPrefix(list2)
	local result = ListMarkers.startNumber(list2)
	local v
	local function appendItem()
		if splitParent ~= nil and v ~= nil then
			out = object:append(splitParent, "LIST")
		end
		local prefix = if result == nil then bulletPrefix else ListMarkers.orderedPrefix(result)
		if result ~= nil then
			result += 1
		end
		local result2 = object:append(out, "LIST_ITEM", { prefix = prefix })
		v = result2
		return result2
	end

	for _, v2 in object:_units(list2, true) do
		local block = v2.block
		if block ~= nil and block.kind == "ListItem" then
			local result2 = appendItem()
			local units = object:_units(block, false)
			local block2
			for _, unit in units do
				if Children.isList(unit) then
					block2 = unit.block
					break
				end
			end
			object:_flattenUnits(units, result2, { except = block2, gap = "ListItemBlocks" }, block)
			if block2 ~= nil then
				table.insert(list, { list = block2, out = object:append(out, "LIST") })
			end
		else
			object:_flattenUnits({ v2 }, v or appendItem())
		end
	end
end

local Rules = {}

function Rules.list(p)
	local flag = p == nil or p.splitLooseTopLevel ~= false
	return function(list, object)
		local list2 = {
			{
				list = list,
				out = object:block("LIST"),
				splitParent = if flag and object.depth == 0 then object.parent else nil,
			},
		}
		while #list2 > 0 do
			appendListItems(table.remove(list2), list2, object)
		end
	end
end

function Rules.quote(value)
	local nested = value ~= nil and value.nested or "flatten"
	if nested ~= "flatten" and nested ~= "drop" then
		error(`Rules.quote's nested must be "flatten" or "drop", not {nested}`)
	end
	local drop = if nested == "drop" then table.freeze({ BlockQuote = true }) else nil
	return function(p, object)
		object:flatten(p, object:block("QUOTE"), { gap = "QuoteBlocks", drop = drop })
	end
end

function Rules.codeBlock()
	return function(data, object)
		local info = if data.kind == "FencedCodeBlock" then data.info else nil
		local v
		if info ~= nil and info ~= "" then
			local start = string.find(info, " ", 1, true)
			v = { language = if start then string.sub(info, 1, start - 1) else info }
		end
		local block = object:block("CODE_BLOCK", v)
		local literal = data.literal or ""
		if string.sub(literal, -1) == "\n" then
			literal = string.sub(literal, 1, -2)
		end
		block.text = literal
	end
end

function Rules.divider()
	return function(_, object)
		object:block("DIVIDER")
	end
end

function Rules.tableBlock(p: number?)
	return function(p2, object)
		local block = object:block("TABLE")
		local count = 0
		for k in object:childrenOf(p2) do
			local text = k.kind == TableKind.TableHead and "TABLE_HEADER" or "TABLE_ROW"

			for k2 in object:childrenOf(k) do
				count += 1
				if p ~= nil and count > p then
					error(`Aborting parsing because maximum number of table rows reached (maxCells = {p})`, 0)
				end
				local result = object:append(block, text)
				for k3 in object:childrenOf(k2) do
					local alignment = k3.alignment
					local v
					if alignment ~= nil then
						v = { alignment = alignments[alignment] }
					end

					object:adaptInlinesOf(k3, object:append(result, "TABLE_CELL", v))
				end
			end
		end
	end
end

function Rules.htmlBlock()
	return function(p, object)
		local block = object:block("PARAGRAPH")
		local literal = p.literal
		if literal ~= nil and literal ~= "" then
			object:append(block, "TEXT").text = literal
		end
	end
end

function Rules.code()
	return function(p, object)
		local result = object:append(object.parent, "STYLED_TEXT", { style = "INLINE_CODE" })
		local literal = p.literal
		if literal ~= nil and literal ~= "" then
			object:append(result, "TEXT").text = literal
		end
	end
end

function Rules.hardLineBreak()
	return function(_, object)
		object:append(object.parent, "BREAK")
	end
end

function Rules.link()
	return function(p, object)
		local result = object:append(object.parent, "LINK", optionalAttributes(p.destination, p.title)) -- inferred equivalent call
		object:adaptInlinesOf(p, result)
	end
end

function Rules.image()
	return function(p, object)
		local result = object:append(object.parent, "IMAGE", optionalAttributes(p.destination, p.title)) -- inferred equivalent call
		result.text = object:plainText(p)
	end
end

return Rules