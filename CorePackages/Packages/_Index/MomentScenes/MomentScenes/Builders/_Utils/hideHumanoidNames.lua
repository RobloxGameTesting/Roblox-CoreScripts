local function hideHumanoid(humanoid) -- 2 equivalent calls inferred from this helper
	humanoid.NameOcclusion = Enum.NameOcclusion.OccludeAll
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.NameDisplayDistance = 0
end

local function hideHumanoidNames(humanoid)
	if humanoid:IsA("Humanoid") then
		hideHumanoid(humanoid) -- inferred equivalent call
	end
	for _, humanoid2 in humanoid:GetDescendants() do
		if humanoid2:IsA("Humanoid") then
			hideHumanoid(humanoid2) -- inferred equivalent call
		end
	end
end

return hideHumanoidNames