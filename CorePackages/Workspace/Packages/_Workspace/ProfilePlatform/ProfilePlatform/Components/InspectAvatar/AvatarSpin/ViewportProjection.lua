local ViewportProjection = {}

function ViewportProjection.worldToViewport(
	cframe: CFrame,
	degrees: number,
	viewportSize: Vector2,
	worldPoint: Vector3
): (Vector2, number)
	local localPoint = cframe:PointToObjectSpace(worldPoint)
	local v = -localPoint.Z
	if v <= 0.001 or viewportSize.X <= 0 or viewportSize.Y <= 0 then
		return Vector2.zero, math.min(v, 0)
	end
	local v2 = math.tan(math.rad(degrees) / 2)
	local ratio = v2 * viewportSize.X / viewportSize.Y
	local ratio2 = localPoint.X / v / ratio
	local ratio3 = localPoint.Y / v / v2
	return Vector2.new((ratio2 + 1) * 0.5 * viewportSize.X, (1 - ratio3) * 0.5 * viewportSize.Y), v
end

function ViewportProjection.viewportToRay(cframe: CFrame, degrees: number, vector: Vector2, vector_2: Vector2): Vector3
	if vector.X <= 0 or vector.Y <= 0 then
		return cframe.LookVector
	end
	local v = math.tan(math.rad(degrees) / 2)
	local ratio = v * vector.X / vector.Y
	local v2 = vector_2.X / vector.X * 2 - 1
	local remaining = 1 - vector_2.Y / vector.Y * 2
	return cframe:VectorToWorldSpace(Vector3.new(v2 * ratio, remaining * v, -1)).Unit
end

function ViewportProjection.isInsideViewport(vector: Vector2, vector_2: Vector2, y: number): boolean
	return vector.X >= -y and vector.Y >= -y and vector.X <= vector_2.X + y and vector.Y <= vector_2.Y + y
end

function ViewportProjection.projectBounds(instance, data)
	local cframe, size = instance:GetBoundingBox()
	local x, y, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	for _, v in { -0.5, 0.5 } do
		for _, v2 in { -0.5, 0.5 } do
			for _, v3 in { -0.5, 0.5 } do
				local worldPoint = cframe:PointToWorldSpace(Vector3.new(v * size.X, v2 * size.Y, v3 * size.Z))
				local worldToViewport, v4 = ViewportProjection.worldToViewport(
					data.cameraCFrame,
					data.fieldOfView,
					data.viewportSize,
					worldPoint
				)
				if v4 > 0 then
					x = math.min(x, worldToViewport.X)
					y = math.min(y, worldToViewport.Y)
					maxX = math.max(maxX, worldToViewport.X)
					maxY = math.max(maxY, worldToViewport.Y)
				end
			end
		end
	end
	if x == math.huge then
		return nil
	end
	return { x = x, y = y, width = maxX - x, height = maxY - y }
end

return ViewportProjection