local Easing = require(script.Parent.Easing)
local ItemAnchors = require(script.Parent.ItemAnchors)
local ViewportProjection = require(script.Parent.ViewportProjection)

local ItemVisibility = {}

function ItemVisibility.anchorPosition(anchor): Vector3
	return anchor.part.CFrame:PointToWorldSpace(anchor.offset)
end

function ItemVisibility.facingWeight(anchor, cframe: CFrame, position: Vector3, anchorPosition: Vector3)
	local normal = anchor.normal
	if not normal then
		return anchor.weight
	end
	local worldVector = cframe:VectorToWorldSpace(normal)
	local direction = (position - anchorPosition).Unit
	local dot = worldVector:Dot(direction)
	return Easing.smoothstep(math.cos(math.rad(anchor.zeroDegrees)), math.cos(math.rad(anchor.fullDegrees)), dot)
		* anchor.weight
end

function ItemVisibility.evaluate(items, data, callback)
	local position = data.cameraCFrame.Position
	local result = {}
	for _, item in items do
		local v
		for _, anchor in item.anchors do
			local anchorPosition = ItemVisibility.anchorPosition(anchor)
			local facing = ItemVisibility.facingWeight(anchor, data.rootCFrame, position, anchorPosition)
			local position2, v2 = ViewportProjection.worldToViewport(
				data.cameraCFrame,
				data.fieldOfView,
				data.viewportSize,
				anchorPosition
			)
			local v3 = facing > 0
				and v2 > 0
				and ViewportProjection.isInsideViewport(position2, data.viewportSize, -4)
				and callback(position, anchorPosition, anchor)
			local weight = if v3 then facing else 0
			if v == nil or weight > v.weight then
				v = { itemId = item.itemId, position = position2, facing = facing, weight = weight }
			end
		end
		if v then
			table.insert(result, v)
		end
	end
	return result
end

function ItemVisibility.visibleCharacterParams(instance, instance2): RaycastParams
	local filterDescendantsInstances = {}
	for _, child in instance:GetChildren() do
		if child ~= instance2 then
			table.insert(filterDescendantsInstances, child)
		end
	end
	for _, part in instance2:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency >= 1 then
			table.insert(filterDescendantsInstances, part)
		end
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = filterDescendantsInstances
	return raycastParams
end

function ItemVisibility.createRaycastCheck(object, instance)
	local raycastParams = ItemVisibility.visibleCharacterParams(object, instance)
	return function(origin: Vector3, vector3: Vector3, p): boolean
		local difference = vector3 - origin
		local raycastResult = object:Raycast(origin, difference * 1.02, raycastParams)
		if raycastResult == nil then
			return true
		end
		if raycastResult.Instance == p.target or raycastResult.Instance:IsDescendantOf(p.target) then
			return true
		end
		return raycastResult.Distance >= difference.Magnitude - 0.08
	end
end

return ItemVisibility