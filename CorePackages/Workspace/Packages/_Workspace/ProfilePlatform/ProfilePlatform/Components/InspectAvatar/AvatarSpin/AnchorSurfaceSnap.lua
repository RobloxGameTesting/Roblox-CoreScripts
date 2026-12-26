local ItemAnchors = require(script.Parent.ItemAnchors)

local AnchorSurfaceSnap = {}

local function perpendicularAxes(vector: Vector3): (Vector3, Vector3) -- 1 equivalent call inferred from this helper
	local v = if math.abs(vector.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis
	local unit = vector:Cross(v).Unit
	local unit2 = vector:Cross(unit).Unit
	return unit, unit2
end

local function medoid(positions)
	local position = positions[1]
	local minSum = math.huge
	for _, position2 in positions do
		local sum = 0
		for _, position3 in positions do
			sum += (position2 - position3).Magnitude
		end
		if sum < minSum then
			position = position2
			minSum = sum
		end
	end
	return position
end

local function isSnappable(anchor): boolean -- 1 equivalent call inferred from this helper
	local part = anchor.part
	return part:IsDescendantOf(anchor.target) and part:FindFirstChildWhichIsA("SpecialMesh") == nil
end

function AnchorSurfaceSnap.snapAnchor(object, anchor, cframe: CFrame, vector3: Vector3)
	if not isSnappable(anchor) then -- inferred equivalent call
		return anchor
	end

	local part = anchor.part
	local worldPoint = part.CFrame:PointToWorldSpace(anchor.offset)
	local normal = anchor.normal
	local v = if normal then cframe:VectorToWorldSpace(normal) else vector3 - worldPoint
	if v.Magnitude < 1e-6 then
		return anchor
	end
	v = v.Unit
	local unit, unit2 = perpendicularAxes(v) -- inferred equivalent call
	local halfMagnitude = part.Size.Magnitude / 2

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { anchor.target }

	local positions = {}
	for i = 0, 6 do
		for j = 0, 6 do
			local product = (i / 6 * 2 - 1) * halfMagnitude
			local product2 = (j / 6 * 2 - 1) * halfMagnitude
			local origin = worldPoint + v * (halfMagnitude * 2) + unit * product + unit2 * product2
			local raycastResult = object:Raycast(origin, -v * (halfMagnitude * 4), raycastParams)
			if raycastResult then
				table.insert(positions, raycastResult.Position)
			end
		end
	end
	if #positions == 0 then
		return anchor
	end

	local clone = table.clone(anchor)
	clone.offset = part.CFrame:PointToObjectSpace(medoid(positions) + v * 0.02)
	return clone
end

function AnchorSurfaceSnap.snap(object, items, cframe: CFrame, vector3: Vector3)
	local result = {}
	for _, item in items do
		local anchors = {}
		for _, anchor in item.anchors do
			table.insert(anchors, AnchorSurfaceSnap.snapAnchor(object, anchor, cframe, vector3))
		end
		table.insert(result, { itemId = item.itemId, anchors = anchors })
	end
	return result
end

return AnchorSurfaceSnap