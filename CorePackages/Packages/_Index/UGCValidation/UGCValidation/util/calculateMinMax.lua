local function compare(vector: Vector3?, vector_2: Vector3?, callback): Vector3?
	if vector and vector_2 then
		return Vector3.new(
			callback(vector.X, vector_2.X),
			callback(vector.Y, vector_2.Y),
			callback(vector.Z, vector_2.Z)
		)
	end

	return vector or vector_2
end

local function calculateMinMax(
	vector: Vector3?,
	vector_2: Vector3?,
	vector_3: Vector3?,
	vector_4: Vector3?
): (Vector3?, Vector3?)
	local min = math.min
	local v
	if vector and vector_3 then
		v = Vector3.new(min(vector.X, vector_3.X), min(vector.Y, vector_3.Y), min(vector.Z, vector_3.Z))
	else
		v = vector or vector_3
	end

	local max = math.max

	if vector_2 and vector_4 then
		return v, Vector3.new(max(vector_2.X, vector_4.X), max(vector_2.Y, vector_4.Y), max(vector_2.Z, vector_4.Z))
	end

	return v, vector_2 or vector_4
end

return calculateMinMax