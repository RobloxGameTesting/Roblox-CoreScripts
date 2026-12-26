local CurveAnimTranslationUtils = {}

function CurveAnimTranslationUtils.translationExceedsThreshold(instance, p: number)
	local position = instance:FindFirstChild("Position")
	if not position or not position:IsA("Vector3Curve") then
		return false, 0
	end

	local vector3 = Vector3.new(unpack(position:GetValueAtTime(0)))

	local times = {}
	for _, childName in { "X", "Y", "Z" } do
		local floatCurve = position:FindFirstChild(childName)
		if floatCurve and floatCurve:IsA("FloatCurve") then
			for _, key in floatCurve:GetKeys() do
				table.insert(times, key.Time)
			end
		end
	end

	local maxDistance = 0
	for _, time in times do
		local vector3_2 = Vector3.new(unpack(position:GetValueAtTime(time)))
		local distance = (vector3_2 - vector3).Magnitude
		if distance > maxDistance then
			maxDistance = distance
		end
	end

	return maxDistance > p, maxDistance
end

return CurveAnimTranslationUtils