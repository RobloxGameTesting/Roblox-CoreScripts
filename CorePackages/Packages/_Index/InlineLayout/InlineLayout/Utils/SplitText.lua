local Utils = script:FindFirstAncestor("Utils")
local parent = Utils.Parent

local TextSplitBy = require(parent.Enums.TextSplitBy)

local function isWhitespace(char: string): boolean -- 1 equivalent call inferred from this helper
	return char:match("%s") ~= nil
end

local function codepointEnd(text: string, codepointIndex: number) -- 1 equivalent call inferred from this helper
	local result = utf8.offset(text, codepointIndex + 1)

	return if result ~= nil then result - 1 else #text
end

local class = {}
class.__index = class

function class.new(text: string, p: number, p2: number, p3: number)
	local self = setmetatable({}, class)
	self._text = text
	self._initialGuess = self:_guessInitialBreak(p, p2, p3)
	self._index = self._initialGuess

	self:setDirection(1)
	return self
end

function class:_guessInitialBreak(_: number, p: number, p2: number): number
	return math.max(math.floor(#self._text * p2 / p), 1)
end

function class:findPossibleBreak()
	local index = self._index
	while self.direction == 1 and index <= #self._text or self.direction == -1 and index > 0 do
		if isWhitespace(self._text:sub(index, index)) then -- inferred equivalent call
			self._index = index + self._step

			return index - 1
		end
		index += self._step
	end
	return index
end

function class:setDirection(direction: number)
	self.direction = direction

	if direction ~= 1 then
		self._index = self._initialGuess
	end
	self._step = if direction == 1 then 1 else -1
end

local class2 = {}
class2.__index = class2

function class2.new(text: string, p: number, p2: number, p3: number)
	local self = setmetatable({}, class2)
	self._text = text
	self._initialGuess = self:_guessInitialBreak(p, p2, p3)
	self._codepointIndex = self._initialGuess
	self._step = 0
	return self
end

function class2:_guessInitialBreak(p: number, p2: number, p3: number): number
	return math.max(math.floor(p * p3 / p2), 1)
end

function class2:findPossibleBreak()
	self._codepointIndex += self._step
	return codepointEnd(self._text, self._codepointIndex) -- inferred equivalent call
end

function class2:setDirection(direction)
	self.direction = direction
	self._step = if direction == 1 then 1 else -1
end

local function splitWith(class, callback, text: string, p: number, p2: number, p3: number)
	local object = class.new(text, p, p2, p3)

	local possibleBreak = object:findPossibleBreak()
	local text2 = text:sub(1, possibleBreak)
	local result = callback(text2)
	local direction = if result > p3 then -1 else 1

	local currentPossibleBreak = possibleBreak

	object:setDirection(direction)

	local count = 0

	while count < p do
		possibleBreak = object:findPossibleBreak()

		text2 = text:sub(1, possibleBreak)
		local result2 = callback(text2)
		local sign = if result2 > p3 then -1 else 1

		if direction ~= sign then
			if direction ~= 1 then
				break
			end
			local currentPossibleBreak2 = currentPossibleBreak
			local text3 = text:sub(1, currentPossibleBreak2)

			return text3, currentPossibleBreak2
		end
		direction = sign
		currentPossibleBreak = possibleBreak
		count += 1
	end
	return text2, possibleBreak
end

local function split(p, callback, text: string, p2: number)
	local result = utf8.len(text)
	if result == nil then
		warn("Failed to get string length, it is probably malformed or non utf8")
		return text
	end

	local result2 = callback(text)

	if result2 <= p2 then
		return text
	end

	local class3 = if p == TextSplitBy.Word then class else class2

	local v, v2 = splitWith(class3, callback, text, result, result2, p2)

	if v2 == 0 or v2 == #text then
		return text
	end

	local text2 = text:sub(v2 + 1)

	return v, text2
end

return split