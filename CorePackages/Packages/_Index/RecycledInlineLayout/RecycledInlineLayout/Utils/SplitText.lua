local splitBy = table.freeze({
	Word = "Word",
	Symbol = "Symbol",
})

local function isWhitespace(char: string): boolean -- 1 equivalent call inferred from this helper
	return char:match("%s") ~= nil
end

local function codepointEnd(text: string, codepointIndex: number) -- 1 equivalent call inferred from this helper
	local result = utf8.offset(text, codepointIndex + 1)
	return if result ~= nil then result - 1 else #text
end

local function newState(text: string) -- 2 equivalent calls inferred from this helper
	return { _text = text, _initialGuess = 1, _index = 1, _codepointIndex = 1, _step = 0, direction = 1 }
end

local class = {}

function class.new(text: string, p: number, p2: number, p3: number)
	local state = newState(text) -- inferred equivalent call
	state._initialGuess = class._guessInitialBreak(state, p, p2, p3)
	state._index = state._initialGuess
	class.setDirection(state, 1)
	return state
end

function class._guessInitialBreak(self, _: number, p: number, p2: number): number
	return math.max(math.floor(#self._text * p2 / p), 1)
end

function class.findPossibleBreak(self)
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

function class.setDirection(self, direction: number)
	self.direction = direction
	if direction ~= 1 then
		self._index = self._initialGuess
	end
	self._step = if direction == 1 then 1 else -1
end

local class2 = {}

function class2.new(text: string, p: number, p2: number, p3: number)
	local state = newState(text) -- inferred equivalent call
	state._initialGuess = class2._guessInitialBreak(state, p, p2, p3)
	state._codepointIndex = state._initialGuess
	return state
end

function class2._guessInitialBreak(_, p: number, p2: number, p3: number): number
	return math.max(math.floor(p * p3 / p2), 1)
end

function class2.findPossibleBreak(self)
	self._codepointIndex += self._step
	return codepointEnd(self._text, self._codepointIndex) -- inferred equivalent call
end

function class2.setDirection(self, direction: number)
	self.direction = direction
	self._step = if direction == 1 then 1 else -1
end

local function splitWith(data, callback, text: string, p: number, p2: number, p3: number)
	local object = data.new(text, p, p2, p3)

	local possibleBreak = data.findPossibleBreak(object)
	local text2 = text:sub(1, possibleBreak)
	local result = callback(text2)
	local sign = if result > p3 then -1 else 1
	local currentPossibleBreak = possibleBreak

	data.setDirection(object, sign)

	local count = 0
	while count < p do
		possibleBreak = data.findPossibleBreak(object)
		text2 = text:sub(1, possibleBreak)
		local result2 = callback(text2)
		local sign2 = if result2 > p3 then -1 else 1

		if sign ~= sign2 then
			if sign ~= 1 then
				break
			end
			local currentPossibleBreak2 = currentPossibleBreak
			local text3 = text:sub(1, currentPossibleBreak2)

			return text3, currentPossibleBreak2
		end
		sign = sign2
		currentPossibleBreak = possibleBreak
		count += 1
	end
	return text2, possibleBreak
end

local function split(word: string, callback, text: string, p: number)
	local result = utf8.len(text)
	if result == nil then
		warn("Failed to get string length, it is probably malformed or non utf8")
		return text
	end

	local result2 = callback(text)
	if result2 <= p then
		return text
	end

	local data = if word == splitBy.Word then class else class2
	local v, v2 = splitWith(data, callback, text, result, result2, p)

	if v2 == 0 or v2 == #text then
		return text
	end

	local text2 = text:sub(v2 + 1)
	return v, text2
end

return {
	split = split,
	SplitBy = splitBy,
}