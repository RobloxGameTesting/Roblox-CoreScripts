local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local Node = require(CommonMark.node.Node)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)

local DocumentBlockParser = setmetatable({}, { __index = AbstractBlockParser })
DocumentBlockParser.__index = DocumentBlockParser

function DocumentBlockParser.new()
	return setmetatable({ _document = Nodes.Document() }, DocumentBlockParser)
end

function DocumentBlockParser:isContainer(): boolean
	return true
end

function DocumentBlockParser:canContain(_): boolean
	return true
end

function DocumentBlockParser:getBlock()
	return self._document
end

function DocumentBlockParser:tryContinue(object)
	return BlockContinue.atIndex(object:getIndex())
end

return DocumentBlockParser