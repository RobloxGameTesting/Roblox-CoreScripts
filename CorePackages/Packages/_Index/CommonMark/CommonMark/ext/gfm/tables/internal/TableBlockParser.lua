local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local BlockStart = require(CommonMark.parser.block.BlockStart)
local Characters = require(CommonMark.text.Characters)
local InlineParser = require(CommonMark.parser.InlineParser)
local MatchedBlockParser = require(CommonMark.parser.block.MatchedBlockParser)
local Node = require(CommonMark.node.Node)
local ParserState = require(CommonMark.parser.block.ParserState)
local SourceLine = require(CommonMark.parser.SourceLine)
local SourceLines = require(CommonMark.parser.SourceLines)
local SourceSpan = require(CommonMark.node.SourceSpan)
local TableBlock = require(CommonMark.ext.gfm.tables.TableBlock)
local TableBody = require(CommonMark.ext.gfm.tables.TableBody)
local TableCell = require(CommonMark.ext.gfm.tables.TableCell)
local TableHead = require(CommonMark.ext.gfm.tables.TableHead)
local TableRow = require(CommonMark.ext.gfm.tables.TableRow)

local byte, concat = string.byte, table.concat

local TableBlockParser = setmetatable({}, { __index = AbstractBlockParser })
TableBlockParser.__index = TableBlockParser

local function new(columns, line, maxCells: number?)
	return setmetatable({
		_block = TableBlock(),
		_rowLines = { line },
		_columns = columns,
		_maxCells = maxCells,
		_cells = 0,
		_canHaveLazyContinuationLines = true,
	}, TableBlockParser)
end

function TableBlockParser:canHaveLazyContinuationLines()
	return self._canHaveLazyContinuationLines
end

function TableBlockParser:getBlock()
	return self._block
end

function TableBlockParser:tryContinue(object)
	local content = object:getLine():getContent()
	local result = Characters.find(124, content, object:getNextNonSpaceIndex())
	if result ~= -1 then
		if
			result == object:getNextNonSpaceIndex()
			and Characters.skipSpaceTab(content, result + 1, #content) == #content
		then
			self._canHaveLazyContinuationLines = false
			return BlockContinue.none()
		end

		return BlockContinue.atIndex(object:getIndex())
	end
	return BlockContinue.none()
end

function TableBlockParser:addLine(rowLine)
	table.insert(self._rowLines, rowLine)
end

local function flushRun(list, content: string, p: number, p2: number) -- 3 equivalent calls inferred from this helper
	if p < p2 then
		table.insert(list, string.sub(content, p + 1, p2))
	end
end

local function split(line)
	local content = line:getContent()
	local skipSpaceTab = Characters.skipSpaceTab(content, 0, #content)
	local currentSkipSpaceTab = skipSpaceTab
	local v = #content
	if byte(content, skipSpaceTab + 1) == 124 then
		currentSkipSpaceTab = skipSpaceTab + 1

		local skipSpaceTabBackwards = Characters.skipSpaceTabBackwards(content, #content - 1, currentSkipSpaceTab)
		v = skipSpaceTabBackwards + 1
	end
	local result = {}
	local list = {}

	local currentSkipSpaceTab2 = currentSkipSpaceTab
	local currentSkipSpaceTab3 = currentSkipSpaceTab
	while v > currentSkipSpaceTab2 do
		local byte2 = byte(content, currentSkipSpaceTab2 + 1)
		if byte2 == 92 then
			flushRun(list, content, currentSkipSpaceTab3, currentSkipSpaceTab2) -- inferred equivalent call
			if v > currentSkipSpaceTab2 + 1 and byte(content, currentSkipSpaceTab2 + 2) == 124 then
				table.insert(list, "|")
				currentSkipSpaceTab2 += 1
			else
				table.insert(list, "\\")
			end
			currentSkipSpaceTab3 = currentSkipSpaceTab2 + 1
		elseif byte2 == 124 then
			flushRun(list, content, currentSkipSpaceTab3, currentSkipSpaceTab2) -- inferred equivalent call
			table.insert(
				result,
				SourceLine.of(concat(list), line:substring(currentSkipSpaceTab, currentSkipSpaceTab2):getSourceSpan())
			)
			table.clear(list)

			currentSkipSpaceTab = currentSkipSpaceTab2 + 1
			currentSkipSpaceTab3 = currentSkipSpaceTab2 + 1
		end
		currentSkipSpaceTab2 += 1
	end
	flushRun(list, content, currentSkipSpaceTab3, v) -- inferred equivalent call
	if #list > 0 then
		table.insert(
			result,
			SourceLine.of(concat(list), line:substring(currentSkipSpaceTab, #line:getContent()):getSourceSpan())
		)
	end
	return result
end

local function parseCell(state, object, p: number, object2)
	local maxCells = state._maxCells
	if maxCells ~= nil then
		if maxCells <= state._cells then
			error(`Aborting parsing because maximum number of cells reached (maxCells = {maxCells})`, 0)
		end
		state._cells += 1
	end
	local tableCell = TableCell.new()
	local sourceSpan = object:getSourceSpan()
	if sourceSpan ~= nil then
		tableCell:addSourceSpan(sourceSpan)
	end

	local column = state._columns[p + 1]
	if column ~= nil then
		tableCell.alignment = column.alignment
		tableCell.width = column.width
	end

	local content = object:getContent()
	local skipSpaceTab = Characters.skipSpaceTab(content, 0, #content)
	local skipSpaceTabBackwards = Characters.skipSpaceTabBackwards(content, #content - 1, skipSpaceTab)
	object2:parse(SourceLines.of(object:substring(skipSpaceTab, skipSpaceTabBackwards + 1)), tableCell)

	return tableCell
end

function TableBlockParser:parseInlines(object)
	local block = self._block
	local rowLines = self._rowLines
	local sourceSpans = block:getSourceSpans()

	local sourceSpan = sourceSpans[1]
	local tableHead = TableHead()
	if sourceSpan ~= nil then
		tableHead:addSourceSpan(sourceSpan)
	end
	block:appendChild(tableHead)

	local tableRow = TableRow()
	tableRow:setSourceSpans(tableHead:getSourceSpans())
	tableHead:appendChild(tableRow)

	local result = split(rowLines[1])
	local len = #result
	for i = 0, len - 1 do
		local object2 = result[i + 1]
		local cell = parseCell(self, object2, i, object)
		cell.header = true
		tableRow:appendChild(cell)
	end

	local tableBody

	for i = 2, #rowLines - 1 do
		local rowLine = rowLines[i + 1]
		local sourceSpan2 = sourceSpans[i + 1]
		local result2 = split(rowLine)
		local tableRow2 = TableRow()
		if sourceSpan2 ~= nil then
			tableRow2:addSourceSpan(sourceSpan2)
		end

		for j = 0, len - 1 do
			local object2 = result2[j + 1] or SourceLine.of("", nil)
			local cell = parseCell(self, object2, j, object)
			tableRow2:appendChild(cell)
		end

		if tableBody == nil then
			tableBody = TableBody()
			block:appendChild(tableBody)
		end
		tableBody:appendChild(tableRow2)

		if sourceSpan2 ~= nil then
			tableBody:addSourceSpan(sourceSpan2)
		end
	end
end

local function parseSeparator(content: string)
	local result = {}
	local count = 0
	local flag = false
	local count2 = 0
	local width = 0
	local len = #content
	while count2 < len do
		local byte2 = byte(content, count2 + 1)
		if byte2 == 124 then
			count2 += 1
			count += 1
			if count > 1 then
				return nil
			end

			flag = true
		elseif byte2 == 45 or byte2 == 58 then
			if count == 0 and #result > 0 then
				return nil
			end

			local flag2 = false
			local flag3 = false
			if byte2 == 58 then
				flag2 = true
				count2 += 1
				width += 1
			end
			local flag4 = false
			while count2 < len and byte(content, count2 + 1) == 45 do
				count2 += 1
				width += 1
				flag4 = true
			end
			if not flag4 then
				return nil
			end
			if count2 < len and byte(content, count2 + 1) == 58 then
				flag3 = true
				count2 += 1
				width += 1
			end
			local alignment
			if flag2 and flag3 then
				alignment = TableCell.Alignment.CENTER
			elseif flag2 then
				alignment = TableCell.Alignment.LEFT
			elseif flag3 then
				alignment = TableCell.Alignment.RIGHT
			end
			table.insert(result, { alignment = alignment, width = width })
			width = 0

			count = 0
		elseif byte2 == 32 or byte2 == 9 then
			count2 += 1
		else
			return nil
		end
	end
	if not flag then
		return nil
	end
	return result
end

local Factory = {}
Factory.__index = Factory

function Factory.new(maxCells: number?)
	return setmetatable({ _maxCells = maxCells }, Factory)
end

function Factory:tryStart(object, object2)
	local lines = object2:getParagraphLines():getLines()
	if #lines == 0 then
		return BlockStart.none()
	end
	local content = lines[#lines]:getContent()
	if Characters.find(124, content, 0) ~= -1 then
		local line = object:getLine()
		local substring = line:substring(object:getIndex(), #line:getContent())
		local separator = parseSeparator(substring:getContent())
		if separator ~= nil and #separator > 0 then
			local line2 = lines[#lines]
			local result = split(line2)
			if #separator >= #result then
				local result2 = new(separator, line2, self._maxCells)
				return BlockStart.of(result2):atIndex(object:getIndex()):replaceParagraphLines(1)
			end
		end
	end
	return BlockStart.none()
end

TableBlockParser.Factory = Factory

return TableBlockParser