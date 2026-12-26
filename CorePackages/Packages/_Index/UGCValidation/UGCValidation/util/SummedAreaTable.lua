local class = {}
class.__index = class

function class:ReadPixel(x: number, y: number): Color3
	if self.size.X <= x or self.size.Y <= y or x < 0 or y < 0 then
		return Color3.fromRGB(0, 0, 0)
	end

	local sum = x + y * self.size.X
	local offset = sum * 4
	return Color3.fromRGB(
		buffer.readu8(self.buffer, offset),
		buffer.readu8(self.buffer, offset + 1),
		buffer.readu8(self.buffer, offset + 2)
	)
end

function class.new(object)
	local self = (setmetatable({}, class))
	self.buffer = object:ReadPixelsBuffer(Vector2.new(0, 0), object.Size)
	self.size = object.Size
	return self
end

local SummedAreaTable = {}
SummedAreaTable.__index = SummedAreaTable

function SummedAreaTable.new(size: Vector2, calculateWeightFromColor)
	local self = (setmetatable({}, SummedAreaTable))
	self.size = size
	self.calculateWeightFromColor3 = calculateWeightFromColor
	self.buffer = buffer.create(size.X * size.Y * 4)
	return self
end

function SummedAreaTable:ReadValue(p: number, p2: number): number
	if p < 0 or p2 < 0 then
		return 0
	end
	p = math.min(p, self.size.X - 1)
	p2 = math.min(p2, self.size.Y - 1)

	local sum = p + p2 * self.size.X
	return buffer.readu32(self.buffer, sum * 4)
end

function SummedAreaTable:WriteValue(x: number, y: number, value)
	assert(x < self.size.X and y < self.size.Y and x >= 0 and y >= 0)

	local sum = x + y * self.size.X
	buffer.writeu32(self.buffer, sum * 4, value)
end

function SummedAreaTable:BuildSummedAreaTable(object)
	local object2 = class.new(object)

	assert(object2.size == self.size)
	for i = 0, self.size.Y - 1 do
		for j = 0, self.size.X - 1 do
			local weightFromColor3 = self.calculateWeightFromColor3(object2:ReadPixel(j, i))
			local value = self:ReadValue(j - 1, i)
			local value2 = self:ReadValue(j, i - 1)
			local value3 = self:ReadValue(j - 1, i - 1)
			local value4 = weightFromColor3 + value + value2 - value3
			self:WriteValue(j, i, value4)
		end
	end
end

function SummedAreaTable:GetAreaDensity(vector2: Vector2, vector2_2: Vector2)
	local vector = vector2 - Vector2.one
	local vector_2 = vector2 + vector2_2 - Vector2.one
	local vector2_3 = Vector2.new(vector_2.X, vector.Y)
	local vector2_4 = Vector2.new(vector.X, vector_2.Y)

	return self:ReadValue(vector_2.X, vector_2.Y)
		- self:ReadValue(vector2_3.X, vector2_3.Y)
		- self:ReadValue(vector2_4.X, vector2_4.Y)
		+ self:ReadValue(vector.X, vector.Y)
end

function SummedAreaTable:GetAreaDensityContinuous(vector: Vector2, vector2: Vector2)
	local areaDensityContinuous = 0

	local vector_2 = vector + vector2

	local ceil = vector:Ceil()
	local floor = vector_2:Floor()
	local vector_3 = floor - ceil
	if vector_3.X > 0 and vector_3.Y > 0 then
		areaDensityContinuous += self:GetAreaDensity(ceil, vector_3)
	end

	local vector_4 = ceil - vector
	local vector_5 = vector_2 - floor

	if vector_3.Y > 0 then
		local vector2_2 = Vector2.new(1, vector_3.Y)
		if math.floor(vector.X) < math.floor(vector_2.X) then
			local sum = ceil + Vector2.new(-1, 0)
			local x = vector_4.X
			areaDensityContinuous += self:GetAreaDensity(sum, vector2_2) * x
			local sum2 = ceil + Vector2.new(vector_3.X, 0)
			local x2 = vector_5.X
			areaDensityContinuous += self:GetAreaDensity(sum2, vector2_2) * x2
		else
			local dx = vector_2.X - vector.X
			local sum = ceil + Vector2.new(-1, 0)
			areaDensityContinuous += self:GetAreaDensity(sum, vector2_2) * dx
		end
	end

	if vector_3.X > 0 then
		local vector2_2 = Vector2.new(vector_3.X, 1)
		if math.floor(vector.Y) < math.floor(vector_2.Y) then
			local sum = ceil + Vector2.new(0, -1)
			local y = vector_4.Y
			areaDensityContinuous += self:GetAreaDensity(sum, vector2_2) * y
			local sum2 = ceil + Vector2.new(0, vector_3.Y)
			local y2 = vector_5.Y
			areaDensityContinuous += self:GetAreaDensity(sum2, vector2_2) * y2
		else
			local dy = vector_2.Y - vector.Y
			local sum = ceil + Vector2.new(0, -1)
			areaDensityContinuous += self:GetAreaDensity(sum, vector2_2) * dy
		end
	end

	local x = math.min(ceil.X, vector_2.X) - vector.X
	local y = math.min(ceil.Y, vector_2.Y) - vector.Y
	areaDensityContinuous += self:GetAreaDensity(vector:Floor(), Vector2.new(1, 1)) * x * y

	if math.floor(vector.X) < math.floor(vector_2.X) then
		local x2 = vector_5.X
		local floor2 = Vector2.new(vector_2.X, vector.Y):Floor()
		areaDensityContinuous += self:GetAreaDensity(floor2, Vector2.new(1, 1)) * x2 * y

		if math.floor(vector.Y) < math.floor(vector_2.Y) then
			areaDensityContinuous += self:GetAreaDensity(vector_2:Floor(), Vector2.new(1, 1)) * vector_5.X * vector_5.Y
		end
	end

	if math.floor(vector.Y) < math.floor(vector_2.Y) then
		local y2 = vector_5.Y
		local floor2 = Vector2.new(vector.X, vector_2.Y):Floor()
		areaDensityContinuous += self:GetAreaDensity(floor2, Vector2.new(1, 1)) * x * y2
	end

	return areaDensityContinuous
end

return SummedAreaTable