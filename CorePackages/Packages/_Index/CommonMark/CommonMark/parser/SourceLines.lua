local CommonMark = script:FindFirstAncestor("CommonMark")
local SourceLine = require(CommonMark.parser.SourceLine)
local SourceSpan = require(CommonMark.node.SourceSpan)

local SourceLines = {}
SourceLines.__index = SourceLines

function SourceLines.new()
	return setmetatable({ _lines = {} }, SourceLines)
end

function SourceLines.empty()
	return SourceLines.new()
end

function SourceLines.of(p)
	local sourceLines = SourceLines.new()
	sourceLines:addLine(p)
	return sourceLines
end

function SourceLines.ofList(list)
	local sourceLines = SourceLines.new()
	table.move(list, 1, #list, 1, sourceLines._lines)
	return sourceLines
end

function SourceLines:addLine(line)
	table.insert(self._lines, line)
end

function SourceLines:getLines()
	return self._lines
end

function SourceLines:isEmpty(): boolean
	return #self._lines == 0
end

function SourceLines:getContent(): string
	local contents = table.create(#self._lines)
	for i, line in ipairs(self._lines) do
		contents[i] = line:getContent()
	end
	return table.concat(contents, "\n")
end

function SourceLines:getSourceSpans()
	local sourceSpans = {}
	for _, line in ipairs(self._lines) do
		local sourceSpan = line:getSourceSpan()
		if sourceSpan ~= nil then
			table.insert(sourceSpans, sourceSpan)
		end
	end
	return sourceSpans
end

return SourceLines