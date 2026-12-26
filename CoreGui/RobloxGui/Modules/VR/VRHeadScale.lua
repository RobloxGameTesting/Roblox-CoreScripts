local VRHeadScale = {}

VRHeadScale.SEATED_HEIGHT_RATIO = 0.8

function VRHeadScale.getSubjectHeight(instance)
	local humanoid = instance:FindFirstChild("Humanoid")
	if humanoid and humanoid:GetState() == Enum.HumanoidStateType.Dead then
		return nil
	end

	local rootPart = humanoid and humanoid.RootPart or instance:FindFirstChild("HumanoidRootPart")
	if rootPart and humanoid then
		local hipHeight = humanoid.HipHeight

		if humanoid.RigType == Enum.HumanoidRigType.R6 then
			hipHeight = 2
		end

		if humanoid.AutomaticScalingEnabled then
			local y = rootPart.Size.Y / 2 + 0.5
			return rootPart.Size.Y / 2 + hipHeight + y + humanoid.CameraOffset.Y
		end
		return rootPart.Size.Y / 2 + hipHeight + 2 + humanoid.CameraOffset.Y
	end

	return nil
end

function VRHeadScale.computeHeadScale(p: number, p2: number, p3: number): number
	if p2 < VRHeadScale.SEATED_HEIGHT_RATIO * p3 then
		return p / p3
	end

	return p / p2
end

return VRHeadScale