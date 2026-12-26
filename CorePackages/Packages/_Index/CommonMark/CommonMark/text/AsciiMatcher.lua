local byte = string.byte

local AsciiMatcher = {}
AsciiMatcher.__index = AsciiMatcher

local Builder = {}
Builder.__index = Builder

function AsciiMatcher.new(self)
	return setmetatable({ _set = self._set }, AsciiMatcher)
end

function AsciiMatcher:matches(key: number): boolean
	return self._set[key] == true
end

function AsciiMatcher:newBuilder()
	return Builder.new(table.clone(self._set))
end

function AsciiMatcher.builder()
	return Builder.new({})
end

function AsciiMatcher:builderMatcher()
	return Builder.new(table.clone(self._set))
end

function Builder.new(set)
	return setmetatable({ _set = set }, Builder)
end

function Builder:c(key: number)
	if key > 127 then
		error("Can only match ASCII characters")
	end
	self._set[key] = true
	return self
end

function Builder:anyOf(text: string)
	for i = 0, #text - 1 do
		self:c(byte(text, i + 1))
	end
	return self
end

function Builder:anyOfSet(items)
	for k in items do
		self:c(k)
	end
	return self
end

function Builder:range(start: number, limit: number)
	for i = start, limit do
		self:c(i)
	end
	return self
end

function Builder.build(p)
	return AsciiMatcher.new(p)
end

AsciiMatcher.Builder = Builder

return AsciiMatcher