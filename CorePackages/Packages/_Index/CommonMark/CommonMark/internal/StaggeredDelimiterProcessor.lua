local CommonMark = script:FindFirstAncestor("CommonMark")
local DelimiterProcessor = require(CommonMark.parser.delimiter.DelimiterProcessor)
local DelimiterRun = require(CommonMark.parser.delimiter.DelimiterRun)

local StaggeredDelimiterProcessor = {}
StaggeredDelimiterProcessor.__index = StaggeredDelimiterProcessor

function StaggeredDelimiterProcessor.new(delim: number)
	return setmetatable({
		_delim = delim,
		_minLength = 0,
		_processors = {},
		_rejectsByMultipleOf3Rule = false,
	}, StaggeredDelimiterProcessor)
end

function StaggeredDelimiterProcessor:getOpeningCharacter()
	return self._delim
end

function StaggeredDelimiterProcessor:getClosingCharacter()
	return self._delim
end

function StaggeredDelimiterProcessor:getMinLength()
	return self._minLength
end

function StaggeredDelimiterProcessor:add(processor)
	local minLength = processor:getMinLength()
	local found = false
	for index, processor2 in ipairs(self._processors) do
		local processorMinLength = processor2:getMinLength()
		if processorMinLength < minLength then
			table.insert(self._processors, index, processor)
			found = true
			break
		elseif minLength == processorMinLength then
			local text = string.char(self._delim)
			error(
				`Cannot add two delimiter processors for char '{text}' and minimum length {minLength}; `
					.. `conflicting processors: {tostring(processor2)}, {tostring(processor)}`
			)
		end
	end
	if not found then
		table.insert(self._processors, processor)
		self._minLength = minLength
	end
	local rejectsByMultipleOf3Rule = true
	for _, processor2 in ipairs(self._processors) do
		if processor2._rejectsByMultipleOf3Rule ~= true then
			rejectsByMultipleOf3Rule = false
		end
	end
	self._rejectsByMultipleOf3Rule = rejectsByMultipleOf3Rule
end

function StaggeredDelimiterProcessor:findProcessor(length: number)
	for _, processor in ipairs(self._processors) do
		if processor:getMinLength() <= length then
			return processor
		end
	end
	return self._processors[1]
end

function StaggeredDelimiterProcessor:process(object, p)
	return self:findProcessor(object:length()):process(object, p)
end

return StaggeredDelimiterProcessor