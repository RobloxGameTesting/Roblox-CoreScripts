local CommonMark = script:FindFirstAncestor("CommonMark")
local SourceSpan = require(CommonMark.node.SourceSpan)

local sub = string.sub

local SourceLine = {}
SourceLine.__index = SourceLine

local function new(content: string, sourceSpan) -- 1 equivalent call inferred from this helper
	return setmetatable({
		_content = content,
		_sourceSpan = sourceSpan,
	}, SourceLine)
end

function SourceLine.of(content: string, sourceSpan)
	return new(content, sourceSpan) -- inferred equivalent call
end

function SourceLine:getContent()
	return self._content
end

function SourceLine:getSourceSpan()
	return self._sourceSpan
end

function SourceLine:substring(p: number, p2: number)
	local content = self._content

	if p < 0 or p2 < p or p2 > #content then
		error(`begin {p}, end {p2}, length {#content}`)
	end
	local content2 = sub(content, p + 1, p2)
	local sourceSpan
	local _sourceSpan = self._sourceSpan
	if _sourceSpan ~= nil then
		local difference = p2 - p
		if difference ~= 0 then
			local sum = _sourceSpan:getColumnIndex() + p
			local sum2 = _sourceSpan:getInputIndex() + p
			sourceSpan = SourceSpan.of(_sourceSpan:getLineIndex(), sum, sum2, difference)
		end
	end
	return SourceLine.of(content2, sourceSpan)
end

return SourceLine