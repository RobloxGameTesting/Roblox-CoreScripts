local CommonMark = script:FindFirstAncestor("CommonMark")
local DelimiterProcessor = require(CommonMark.parser.delimiter.DelimiterProcessor)
local DelimiterRun = require(CommonMark.parser.delimiter.DelimiterRun)
local Nodes = require(CommonMark.node.Nodes)
local SourceSpans = require(CommonMark.node.SourceSpans)
local Strikethrough = require(CommonMark.ext.gfm.strikethrough.Strikethrough)

local StrikethroughDelimiterProcessor = {}
StrikethroughDelimiterProcessor.__index = StrikethroughDelimiterProcessor

function StrikethroughDelimiterProcessor.new(flag: boolean?)
	return setmetatable({ _requireTwoTildes = flag == true }, StrikethroughDelimiterProcessor)
end

function StrikethroughDelimiterProcessor:getOpeningCharacter(): number
	return 126
end

function StrikethroughDelimiterProcessor:getClosingCharacter(): number
	return 126
end

function StrikethroughDelimiterProcessor:getMinLength(): number
	return if self._requireTwoTildes then 2 else 1
end

function StrikethroughDelimiterProcessor:process(object, object2)
	if object:length() == object2:length() and object:length() <= 2 then
		local opener = object:getOpener()

		local literal = opener.literal
		local v = if object:length() == 1 then literal else literal .. literal
		local strikethrough = Strikethrough(v)

		local sourceSpans = SourceSpans.new()
		sourceSpans:addAllFrom((object:getOpeners(object:length())))

		for k in Nodes.between(opener, object2:getCloser()) do
			strikethrough:appendChild(k)
			sourceSpans:addAll(k:getSourceSpans())
		end

		sourceSpans:addAllFrom((object2:getClosers(object2:length())))
		strikethrough:setSourceSpans(sourceSpans:getSourceSpans())

		opener:insertAfter(strikethrough)

		return object:length()
	end
	return 0
end

return StrikethroughDelimiterProcessor