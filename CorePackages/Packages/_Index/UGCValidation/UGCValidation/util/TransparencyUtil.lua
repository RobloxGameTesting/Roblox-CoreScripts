local TransparencyUtil = {}

function TransparencyUtil.transformTriangleToWorld(
	vector3: Vector3,
	vector3_2: Vector3,
	vector3_3: Vector3,
	cframe: CFrame,
	vector3_4: Vector3
): (Vector3, Vector3, Vector3, Vector3)
	local product = cframe * (vector3 * vector3_4)
	local product2 = cframe * (vector3_2 * vector3_4)
	local product3 = cframe * (vector3_3 * vector3_4)

	local unit = (product2 - product):Cross(product3 - product).Unit

	return product, product2, product3, unit
end

return TransparencyUtil