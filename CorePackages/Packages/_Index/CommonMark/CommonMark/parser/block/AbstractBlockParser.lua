local CommonMark = script:FindFirstAncestor("CommonMark")
local BlockParser = require(CommonMark.parser.block.BlockParser)
local DefinitionMap = require(CommonMark.node.DefinitionMap)
local InlineParser = require(CommonMark.parser.InlineParser)
local Node = require(CommonMark.node.Node)
local SourceLine = require(CommonMark.parser.SourceLine)
local SourceSpan = require(CommonMark.node.SourceSpan)

local AbstractBlockParser = {}

local definitions = table.freeze({})

function AbstractBlockParser:isContainer(): boolean
	return false
end

function AbstractBlockParser:canHaveLazyContinuationLines(): boolean
	return false
end

function AbstractBlockParser:canContain(_): boolean
	return false
end

function AbstractBlockParser:addLine(_) end

function AbstractBlockParser.addSourceSpan(self, p)
	self:getBlock():addSourceSpan(p)
end

function AbstractBlockParser:getDefinitions()
	return definitions
end

function AbstractBlockParser:closeBlock() end

function AbstractBlockParser:parseInlines(_) end

return AbstractBlockParser