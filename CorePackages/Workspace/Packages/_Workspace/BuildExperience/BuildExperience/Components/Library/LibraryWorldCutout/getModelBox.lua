local function getModelBox(instance)
	local cframe, size = instance:GetBoundingBox()

	if size == Vector3.zero then
		return nil
	end
	local minimum
	local maximum
	for i = -1, 1, 2 do
		for j = -1, 1, 2 do
			for k = -1, 1, 2 do
				local worldPoint = cframe:PointToWorldSpace(size * Vector3.new(i, j, k) / 2)
				minimum = if minimum == nil then worldPoint else minimum:Min(worldPoint)
				maximum = if maximum == nil then worldPoint else maximum:Max(worldPoint)
			end
		end
	end
	return { center = cframe.Position, minimum = minimum, maximum = maximum }
end

return getModelBox