local Extents = {}
Extents.__index = Extents

function Extents.new()
	local self = (setmetatable({}, Extents))
	self.min = Vector3.new(math.huge, math.huge, math.huge)
	self.max = Vector3.new(-math.huge, -math.huge, -math.huge)
	return self
end

function Extents.fromMinMax(a: Vector3, b: Vector3)
	local extents = Extents.new()

	local vector = { X = a.X, Y = a.Y, Z = a.Z }
	local vector_2 = { X = b.X, Y = b.Y, Z = b.Z }

	for _, key in { "X", "Y", "Z" } do
		if vector_2[key] ~= -math.huge and vector[key] ~= math.huge and vector[key] > vector_2[key] then
			local entry = vector[key]
			vector[key] = vector_2[key]
			vector_2[key] = entry
		end
	end

	extents.min = Vector3.new(vector.X, vector.Y, vector.Z)
	extents.max = Vector3.new(vector_2.X, vector_2.Y, vector_2.Z)
	return extents
end

function Extents:unionExtents(b)
	local extents = Extents.new()
	extents.min = self.min:Min(b.min)
	extents.max = self.max:Max(b.max)
	return extents
end

function Extents:intersectExtents(b)
	local vector = { X = math.huge, Y = math.huge, Z = math.huge }
	local vector_2 = { X = -math.huge, Y = -math.huge, Z = -math.huge }
	for _, key in { "X", "Y", "Z" } do
		if self.max[key] < self.min[key] or b.max[key] < b.min[key] then
			continue
		end

		local max = math.max(self.min[key], b.min[key])
		local min = math.min(self.max[key], b.max[key])
		if max <= min then
			vector[key] = max
			vector_2[key] = min
		end
	end
	local extents = Extents.new()
	extents.min = Vector3.new(vector.X, vector.Y, vector.Z)
	extents.max = Vector3.new(vector_2.X, vector_2.Y, vector_2.Z)
	return extents
end

function Extents:expandToInclude(vector3: Vector3)
	local extents = Extents.new()
	extents.min = self.min:Min(vector3)
	extents.max = self.max:Max(vector3)
	return extents
end

function Extents:isValid(): boolean
	for _, key in { "X", "Y", "Z" } do
		if self.max[key] < self.min[key] then
			return false
		end
	end
	return true
end

function Extents:size()
	if self:isValid() then
		return self.max - self.min
	end
	return nil
end

function Extents:center()
	if self:isValid() then
		return (self.max + self.min) / 2
	end
	return nil
end

return Extents