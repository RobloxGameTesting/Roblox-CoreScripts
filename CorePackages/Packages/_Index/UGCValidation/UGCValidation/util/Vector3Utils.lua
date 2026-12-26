local Vector3Utils = {}

function Vector3Utils.isInRange(vector: Vector3, vector_2: Vector3, vector_3: Vector3, flag: boolean?): boolean
	if flag == true then
		return vector.X > vector_2.X
			and vector.X < vector_3.X
			and vector.Y > vector_2.Y
			and vector.Y < vector_3.Y
			and vector.Z > vector_2.Z
			and vector.Z < vector_3.Z
	end
	return vector.X >= vector_2.X
		and vector.X <= vector_3.X
		and vector.Y >= vector_2.Y
		and vector.Y <= vector_3.Y
		and vector.Z >= vector_2.Z
		and vector.Z <= vector_3.Z
end

function Vector3Utils.isFirstLessOrEqual(a: Vector3, b: Vector3): boolean
	return a.X <= b.X and a.Y <= b.Y and a.Z <= b.Z
end

return Vector3Utils