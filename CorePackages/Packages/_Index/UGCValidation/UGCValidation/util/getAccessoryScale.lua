local Players = game:GetService("Players")

local defineFastFlag = game:DefineFastFlag("HumanoidParentNil", false)

local bodyPartRsByName = {}
local instance, humanoid
if not defineFastFlag then
	if game:GetEngineFeature("AsyncRenamesUsedInLuaApps") then
		instance = Players:CreateHumanoidModelFromDescriptionAsync(
			Instance.new("HumanoidDescription"),
			Enum.HumanoidRigType.R15
		)
	else
		instance = Players:CreateHumanoidModelFromDescription(
			Instance.new("HumanoidDescription"),
			Enum.HumanoidRigType.R15
		)
	end

	humanoid = instance:FindFirstChildOfClass("Humanoid")
	assert(humanoid, "Humanoid must exist in character model")

	local bodyTypeScale = humanoid:FindFirstChild("BodyTypeScale")
	local bodyProportionScale = humanoid:FindFirstChild("BodyProportionScale")

	bodyTypeScale.Value = 0
	bodyProportionScale.Value = 0

	for _, part in pairs(instance:GetDescendants()) do
		if part:IsA("BasePart") then
			for _, attachment in part:GetChildren() do
				if attachment:IsA("Attachment") then
					bodyPartRsByName[attachment.Name] = humanoid:GetBodyPartR15(part)
				end
			end
		end
	end
end

return function(p, p2)
	if defineFastFlag and instance == nil then
		if game:GetEngineFeature("AsyncRenamesUsedInLuaApps") then
			instance = Players:CreateHumanoidModelFromDescriptionAsync(
				Instance.new("HumanoidDescription"),
				Enum.HumanoidRigType.R15
			)
		else
			instance = Players:CreateHumanoidModelFromDescription(
				Instance.new("HumanoidDescription"),
				Enum.HumanoidRigType.R15
			)
		end

		humanoid = instance:FindFirstChildOfClass("Humanoid")
		assert(humanoid, "Humanoid must exist in character model")

		local bodyTypeScale = humanoid:FindFirstChild("BodyTypeScale")
		local bodyProportionScale = humanoid:FindFirstChild("BodyProportionScale")

		bodyTypeScale.Value = 0
		bodyProportionScale.Value = 0

		for _, part in pairs(instance:GetDescendants()) do
			if part:IsA("BasePart") then
				for _, attachment in part:GetChildren() do
					if attachment:IsA("Attachment") then
						bodyPartRsByName[attachment.Name] = humanoid:GetBodyPartR15(part)
					end
				end
			end
		end
	end

	if humanoid == nil then
		return Vector3.one
	end
	return humanoid:GetAccessoryHandleScale(p, bodyPartRsByName[p2.Name])
end