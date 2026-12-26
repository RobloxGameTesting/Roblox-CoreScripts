local FloatVector = {}

function FloatVector.new(...)
	local self = setmetatable({}, FloatVector)
	self.data = {}

	local args = { ... }
	if #args == 1 and typeof(args[1]) == "table" then
		if getmetatable(args[1]) == FloatVector then
			args = args[1].data
		else
			args = args[1]
		end
	end

	for _, arg in args do
		if typeof(arg) ~= "number" then
			error("arg to FloatVector.new() not a number")
		else
			table.insert(self.data, arg)
		end
	end
	return self
end

function FloatVector:getSize()
	return #self.data
end

function FloatVector:checkCompatible(b): boolean
	if typeof(self) ~= typeof(FloatVector) or typeof(b) ~= typeof(FloatVector) then
		error("vector operation on non-vector type")
		return false
	end

	if #self.data ~= #b.data then
		error("operating on vectors of different dimension")
		return false
	end
	return true
end

function FloatVector:__index(key)
	if typeof(key) == "number" then
		return self.data[key]
	end

	return FloatVector[key]
end

function FloatVector:__newindex(key, value)
	if typeof(key) == "number" then
		self.data[key] = value
		return
	end

	rawset(self, key, value)
end

function FloatVector.__add(a, b)
	FloatVector.checkCompatible(a, b)
	local list = {}
	for i = 1, #a.data do
		table.insert(list, a.data[i] + b.data[i])
	end
	return FloatVector.new(list)
end

function FloatVector.__sub(a, b)
	FloatVector.checkCompatible(a, b)
	local list = {}
	for i = 1, #a.data do
		table.insert(list, a.data[i] - b.data[i])
	end
	return FloatVector.new(list)
end

function FloatVector.__mul(a, b)
	if typeof(a) == typeof(FloatVector) and typeof(b) == "number" then
		local list = {}
		for _, v in a.data do
			table.insert(list, v * b)
		end
		return FloatVector.new(list)
	end
	FloatVector.checkCompatible(a, b)
	local list = {}
	for i = 1, #a.data do
		table.insert(list, a.data[i] * b.data[i])
	end
	return FloatVector.new(list)
end

function FloatVector.__div(a, b)
	if typeof(a) == typeof(FloatVector) and typeof(b) == "number" then
		local list = {}
		for _, v in a.data do
			table.insert(list, v / b)
		end
		return FloatVector.new(list)
	end
	FloatVector.checkCompatible(a, b)
	local list = {}
	for i = 1, #a.data do
		table.insert(list, a.data[i] / b.data[i])
	end
	return FloatVector.new(list)
end

function FloatVector:dot(p)
	FloatVector.checkCompatible(self, p)
	local sum = 0
	for i = 1, #self.data do
		sum += self.data[i] * p.data[i]
	end
	return sum
end

function FloatVector:cross(b)
	FloatVector.checkCompatible(self, b)
	if #self.data ~= 3 or #b.data ~= 3 then
		error("cross product is only defined for two 3 dimensional vectors")
		return nil
	end
	return FloatVector.new(
		self.data[2] * b.data[3] - self.data[3] * b.data[2],
		self.data[3] * b.data[1] - self.data[1] * b.data[3],
		self.data[1] * b.data[2] - self.data[2] * b.data[1]
	)
end

function FloatVector:magnitude(): number
	local sum = 0
	for _, v in self.data do
		sum += v ^ 2
	end
	return math.sqrt(sum)
end

function FloatVector:fuzzyEq(p, value: number): boolean
	if not FloatVector.checkCompatible(self, p) then
		return false
	end
	value = value or 0.00001
	for i = 1, #self.data do
		if value < math.abs(self.data[i] - p.data[i]) then
			return false
		end
	end
	return true
end

return FloatVector