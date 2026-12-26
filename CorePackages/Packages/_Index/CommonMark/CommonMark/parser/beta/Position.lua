local Position = {}
Position.__index = Position

function Position.new(lineIndex: number, index: number)
	return setmetatable({
		lineIndex = lineIndex,
		index = index,
	}, Position)
end

function Position:equals(p): boolean
	if self == p then
		return true
	end
	if p == nil then
		return false
	end

	return self.lineIndex == p.lineIndex and self.index == p.index
end

local function compare(index: number, index2: number): number -- 2 equivalent calls inferred from this helper
	return if index < index2 then -1 elseif index == index2 then 0 else 1
end

function Position:compareTo(b)
	local compare2 = compare(self.lineIndex, b.lineIndex) -- inferred equivalent call
	if compare2 ~= 0 then
		return compare2
	end
	return compare(self.index, b.index) -- inferred equivalent call
end

return Position