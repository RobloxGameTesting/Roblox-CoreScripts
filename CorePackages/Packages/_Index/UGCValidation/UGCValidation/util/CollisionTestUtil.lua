local CollisionTestUtil = {}

function CollisionTestUtil.pointInAxisAlignedBounds(vector3: Vector3, vector3_2: Vector3, vector: Vector3): boolean
	local vector_2 = vector3 - vector3_2
	return vector_2.X >= -vector.X / 2
		and vector_2.X <= vector.X / 2
		and vector_2.Y >= -vector.Y / 2
		and vector_2.Y <= vector.Y / 2
		and vector_2.Z >= -vector.Z / 2
		and vector_2.Z <= vector.Z / 2
end

return CollisionTestUtil