local parent = script.Parent.Parent

local FloatVector = require(parent.util.FloatVector)

local NelderMead = {}
NelderMead.__index = NelderMead

function NelderMead.new(list, objectFunction, terminateFunction)
	local self = (setmetatable({}, NelderMead))

	if list and #list > 0 then
		local item = list[1]
		for _, item2 in list do
			if not item:checkCompatible(item2) then
				error("initial simplex has vectors that are not compatible")
			end
		end
	else
		error("must provide an initial simplex")
	end

	self.simplex = {}
	for _, item in list do
		table.insert(self.simplex, FloatVector.new(item))
	end
	self.objectFunction = objectFunction
	self.terminateFunction = terminateFunction
	return self
end

function NelderMead:evaluate()
	local simplex = self.simplex

	local dict = {}
	local function fn(key) -- 11 equivalent calls inferred from this helper
		local v = dict[key]
		if not v then
			v = self.objectFunction(key)
			dict[key] = v
		end
		return v
	end

	local count = 0
	while not self.terminateFunction(simplex, count) do
		dict = {}

		table.sort(simplex, function(a, b)
			return fn(a) < fn(b) -- inferred equivalent call
		end)

		local entry = simplex[#simplex]

		local list = {}
		for _ = 1, simplex[1]:getSize() do
			table.insert(list, 0)
		end
		local floatVector = FloatVector.new(list)
		for i = 1, #simplex - 1 do
			floatVector += simplex[i]
		end
		floatVector /= #simplex - 1

		local difference = floatVector - entry
		local sum = entry + difference * 2
		local result = fn(sum) -- inferred equivalent call
		if fn(simplex[1]) < result and fn(simplex[#simplex - 1]) > result then -- inferred equivalent call
			simplex[#simplex] = sum
		elseif fn(simplex[1]) > result then -- inferred equivalent call
			local sum2 = sum + difference

			if fn(sum2) < result then -- inferred equivalent call
				simplex[#simplex] = sum2
			else
				simplex[#simplex] = sum
			end
		else
			local sum2 = entry + difference * 0.5
			local sum3 = entry + difference * 1.5
			local v = if fn(sum2) < fn(sum3) then sum2 else sum3 -- inferred equivalent call
			if fn(v) < fn(simplex[#simplex - 1]) then -- inferred equivalent call
				simplex[#simplex] = v
			else
				for i = 1, #simplex do
					simplex[i] = (simplex[i] - simplex[1]) * 0.8 + simplex[1]
				end
			end
		end

		count += 1
	end
end

function NelderMead:calculateMaxLengthBetweenVertices()
	local maxMagnitude = 0
	for i = 1, #self - 1 do
		for j = i + 1, #self do
			local difference = self[j] - self[i]
			local magnitude = difference:magnitude()
			maxMagnitude = math.max(maxMagnitude, magnitude)
		end
	end

	return maxMagnitude
end

return NelderMead