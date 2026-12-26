local CommonMark = script:FindFirstAncestor("CommonMark")
local CharMatcher = require(CommonMark.text.CharMatcher)
local Position = require(CommonMark.parser.beta.Position)
local SourceLine = require(CommonMark.parser.SourceLine)
local SourceLines = require(CommonMark.parser.SourceLines)
local SourceSpan = require(CommonMark.node.SourceSpan)
local Utf8 = require(CommonMark.internal.port.Utf8)

local byte, char, find, sub = string.byte, string.char, string.find, string.sub

local Scanner = {}
Scanner.__index = Scanner

Scanner.END = 0

function Scanner.new(lines, lineIndex: number, index: number)
	local self = setmetatable({
		_lines = lines,
		_lineIndex = lineIndex,
		_index = index,
		_line = SourceLine.of("", nil),
		_lineLength = 0,
	}, Scanner)
	if #lines > 0 then
		self:checkPosition(lineIndex, index)
		self:setLine(lines[lineIndex + 1])
	end
	return self
end

function Scanner.of(object)
	return Scanner.new(object:getLines(), 0, 0)
end

function Scanner:peek()
	if self._index < self._lineLength then
		return byte(self._line:getContent(), self._index + 1)
	end
	if self._lineIndex < #self._lines - 1 then
		return 10
	end

	return 0
end

function Scanner:peekCodePoint()
	if self._index < self._lineLength then
		return Utf8.codePointAt(self._line:getContent(), self._index)
	end
	if self._lineIndex < #self._lines - 1 then
		return 10
	end

	return 0
end

function Scanner:peekPreviousCodePoint()
	if self._index > 0 then
		return Utf8.codePointBefore(self._line:getContent(), self._index)
	end
	if self._lineIndex > 0 then
		return 10
	end
	return 0
end

function Scanner:hasNext(): boolean
	if self._index < self._lineLength then
		return true
	end

	return self._lineIndex < #self._lines - 1
end

function Scanner:next()
	self._index += 1
	if self._index > self._lineLength then
		self._lineIndex += 1
		if self._lineIndex < #self._lines then
			self:setLine(self._lines[self._lineIndex + 1])
		else
			self:setLine(SourceLine.of("", nil))
		end
		self._index = 0
	end
end

function Scanner:nextChar(p: number): boolean
	if self:peek() == p then
		self:next()
		return true
	end
	return false
end

function Scanner:nextString(p: string): boolean
	if self._index < self._lineLength and self._index + #p <= self._lineLength then
		if sub(self._line:getContent(), self._index + 1, self._index + #p) ~= p then
			return false
		end
		self._index += #p
		return true
	end
	return false
end

function Scanner:matchMultiple(p: number)
	local count = 0
	while self:peek() == p do
		count += 1
		self:next()
	end
	return count
end

function Scanner:match(object)
	local count = 0
	while object:matches(self:peek()) do
		count += 1
		self:next()
	end
	return count
end

function Scanner:whitespace()
	local count = 0
	while true do
		local result = self:peek()
		if result ~= 32 and result ~= 9 and result ~= 10 and result ~= 11 and result ~= 12 and result ~= 13 then
			return count
		end

		count += 1
		self:next()
	end
end

local charPatterns = {}

local function findCharPattern(key: number) -- 1 equivalent call inferred from this helper
	local charPattern = charPatterns[key]
	if charPattern == nil then
		local flag = key >= 48 and key <= 57 or key >= 65 and key <= 90 or key >= 97 and key <= 122
		charPattern = "[\0" .. (flag and "" or "%") .. char(key) .. "]"
		charPatterns[key] = charPattern
	end
	return charPattern
end

function Scanner:findChar(p: number)
	local sum = 0
	while true do
		if self._index < self._lineLength then
			local start = find(self._line:getContent(), findCharPattern(p), self._index + 1) -- inferred equivalent call
			local index = if start ~= nil then start - 1 else self._lineLength
			sum += index - self._index
			self._index = index
		end
		local result = self:peek()
		if result == 0 then
			return -1
		elseif result == p then
			return sum
		end
		sum += 1
		self:next()
	end
end

function Scanner:findMatcher(object)
	local count = 0
	while true do
		local result = self:peek()
		if result == 0 then
			return -1
		elseif object:matches(result) then
			return count
		end
		count += 1
		self:next()
	end
end

function Scanner:position()
	return Position.new(self._lineIndex, self._index)
end

function Scanner:setPosition(position)
	self:checkPosition(position.lineIndex, position.index)
	self._lineIndex = position.lineIndex
	self._index = position.index
	self:setLine(self._lines[self._lineIndex + 1])
end

function Scanner:getSource(p, p2)
	if p.lineIndex == p2.lineIndex then
		local line = self._lines[p.lineIndex + 1]
		local content = line:getContent()

		if p.index < 0 or p.index > p2.index or p2.index > #content then
			error(`begin {p.index}, end {p2.index}, length {#content}`)
		end
		local text = sub(content, p.index + 1, p2.index)
		local result
		local sourceSpan = line:getSourceSpan()
		if sourceSpan ~= nil then
			result = sourceSpan:subSpan(p.index, p2.index)
		end
		return SourceLines.of(SourceLine.of(text, result))
	end
	local empty = SourceLines.empty()

	local line = self._lines[p.lineIndex + 1]
	empty:addLine(line:substring(p.index, #line:getContent()))

	for i = p.lineIndex + 1, p2.lineIndex - 1 do
		empty:addLine(self._lines[i + 1])
	end

	local line2 = self._lines[p2.lineIndex + 1]
	empty:addLine(line2:substring(0, p2.index))
	return empty
end

function Scanner:setLine(line)
	self._line = line
	self._lineLength = #line:getContent()
end

function Scanner:checkPosition(lineIndex: number, index: number)
	if lineIndex < 0 or lineIndex >= #self._lines then
		error(`Line index {lineIndex} out of range, number of lines: {#self._lines}`)
	end
	local line = self._lines[lineIndex + 1]
	if index < 0 or index > #line:getContent() then
		error(`Index {index} out of range, line length: {#line:getContent()}`)
	end
end

return Scanner