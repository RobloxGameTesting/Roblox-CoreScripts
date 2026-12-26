local CommonMark = script:FindFirstAncestor("CommonMark")
local DelimiterProcessor = require(CommonMark.parser.delimiter.DelimiterProcessor)
local DelimiterRun = require(CommonMark.parser.delimiter.DelimiterRun)
local Nodes = require(CommonMark.node.Nodes)
local SourceSpans = require(CommonMark.node.SourceSpans)

local EmphasisDelimiterProcessor = {}
EmphasisDelimiterProcessor.__index = EmphasisDelimiterProcessor

function EmphasisDelimiterProcessor.new(delimiterChar: number, data)
	local minLength = if data ~= nil and data.minLength ~= nil then data.minLength else 1
	if minLength ~= 1 and minLength ~= 2 then
		error(`EmphasisLikeDelimiterProcessor minLength must be 1 or 2, got {minLength}`)
	end
	return setmetatable({
		_delimiterChar = delimiterChar,
		_minLength = minLength,
		_createEmphasis = if data ~= nil and data.createEmphasis ~= nil then data.createEmphasis else Nodes.Emphasis,
		_createStrongEmphasis =
			if data ~= nil and data.createStrongEmphasis ~= nil then data.createStrongEmphasis else Nodes.StrongEmphasis,
		_rejectsByMultipleOf3Rule = true,
	}, EmphasisDelimiterProcessor)
end

function EmphasisDelimiterProcessor:getOpeningCharacter()
	return self._delimiterChar
end

function EmphasisDelimiterProcessor:getClosingCharacter()
	return self._delimiterChar
end

function EmphasisDelimiterProcessor:getMinLength()
	return self._minLength
end

function EmphasisDelimiterProcessor:process(object, object2)
	if
		(object:canClose() or object2:canOpen())
		and object2:originalLength() % 3 ~= 0
		and (object:originalLength() + object2:originalLength()) % 3 == 0
	then
		return 0
	end

	local v, emphasis

	if object:length() >= 2 and object2:length() >= 2 then
		v = 2
		emphasis = self._createStrongEmphasis(string.char(self._delimiterChar, self._delimiterChar))
	else
		v = 1
		emphasis = self._createEmphasis(string.char(self._delimiterChar))
	end

	local empty = SourceSpans.empty()
	empty:addAllFrom((object:getOpeners(v)))

	local opener = object:getOpener()
	for k in Nodes.between(opener, object2:getCloser()) do
		emphasis:appendChild(k)
		empty:addAll(k:getSourceSpans())
	end

	empty:addAllFrom((object2:getClosers(v)))

	emphasis:setSourceSpans(empty:getSourceSpans())
	opener:insertAfter(emphasis)

	return v
end

return EmphasisDelimiterProcessor