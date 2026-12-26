local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local Node = require(CommonMark.node.Node)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)

local ListItemParser = setmetatable({}, { __index = AbstractBlockParser })
ListItemParser.__index = ListItemParser

function ListItemParser.new(markerIndent: number, contentIndent: number)
	local block = Nodes.ListItem()
	block.markerIndent = markerIndent
	block.contentIndent = contentIndent
	return setmetatable({
		_block = block,
		_contentIndent = contentIndent,
		_hadBlankLine = false,
	}, ListItemParser)
end

function ListItemParser:isContainer(): boolean
	return true
end

function ListItemParser:canContain(_): boolean
	if self._hadBlankLine then
		local parent = self._block:getParent()

		if parent ~= nil and (parent.kind == "BulletList" or parent.kind == "OrderedList") then
			parent.tight = false
		end
	end
	return true
end

function ListItemParser:getBlock()
	return self._block
end

function ListItemParser:tryContinue(object)
	if object:isBlank() then
		if self._block:getFirstChild() == nil then
			return BlockContinue.none()
		end
		local block = object:getActiveBlockParser():getBlock()

		self._hadBlankLine = block.kind == "Paragraph" or block.kind == "ListItem"
		return BlockContinue.atIndex(object:getNextNonSpaceIndex())
	end

	if object:getIndent() >= self._contentIndent then
		return BlockContinue.atColumn(object:getColumn() + self._contentIndent)
	end

	return BlockContinue.none()
end

return ListItemParser