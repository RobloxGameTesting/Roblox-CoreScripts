local CommonMark = script:FindFirstAncestor("CommonMark")
local SourceSpan = require(CommonMark.node.SourceSpan)

local SourceSpans = {}
SourceSpans.__index = SourceSpans

function SourceSpans.new()
	return setmetatable({ _sourceSpans = nil }, SourceSpans)
end
function SourceSpans.empty()
	return SourceSpans.new()
end

function SourceSpans:getSourceSpans()
	return if self._sourceSpans ~= nil then self._sourceSpans else {}
end

function SourceSpans:addAllFrom(list)
	for _, item in ipairs(list) do
		self:addAll(item:getSourceSpans())
	end
end

function SourceSpans:addAll(sourceSpans)
	if #sourceSpans == 0 then
		return
	end

	if self._sourceSpans == nil then
		self._sourceSpans = {}
	end
	local _sourceSpans = self._sourceSpans

	if #_sourceSpans == 0 then
		table.move(sourceSpans, 1, #sourceSpans, 1, _sourceSpans)
	else
		local v = #_sourceSpans - 1
		local sourceSpan = _sourceSpans[v + 1]
		local sourceSpan2 = sourceSpans[1]
		if sourceSpan:getInputIndex() + sourceSpan:getLength() == sourceSpan2:getInputIndex() then
			_sourceSpans[v + 1] = SourceSpan.of(
				sourceSpan:getLineIndex(),
				sourceSpan:getColumnIndex(),
				sourceSpan:getInputIndex(),
				sourceSpan:getLength() + sourceSpan2:getLength()
			)
			table.move(sourceSpans, 2, #sourceSpans, #_sourceSpans + 1, _sourceSpans)
		else
			table.move(sourceSpans, 1, #sourceSpans, #_sourceSpans + 1, _sourceSpans)
		end
	end
end

return SourceSpans