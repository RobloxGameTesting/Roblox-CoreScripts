local function viewerWorldRaycast(object: Camera, instance, vector: Vector2): RaycastResult?
	local ray = object:ScreenPointToRay(vector.X, vector.Y)
	local filterDescendantsInstances = {}
	local terrain = instance:FindFirstChildWhichIsA("Terrain")
	if terrain ~= nil then
		table.insert(filterDescendantsInstances, terrain)
	end
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.BruteForceAllSlow = true
	for _ = 1, 50 do
		raycastParams.FilterDescendantsInstances = filterDescendantsInstances
		local raycastResult = instance:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
		if raycastResult == nil then
			return nil
		end
		local instance2 = raycastResult.Instance
		if instance2:IsA("BasePart") and instance2.Transparency < 1 then
			return raycastResult
		end
		table.insert(filterDescendantsInstances, instance2)
	end
	return nil
end

return viewerWorldRaycast