local Players = game:GetService("Players")

local RigBuilder = {}

function RigBuilder.createDefaultCharacter(flag: boolean)
	local defaultCharacter
	if game:GetEngineFeature("AsyncRenamesUsedInLuaApps") then
		defaultCharacter = Players:CreateHumanoidModelFromDescriptionAsync(
			Instance.new("HumanoidDescription"),
			Enum.HumanoidRigType.R15
		)
	else
		defaultCharacter = game.Players:CreateHumanoidModelFromDescription(
			Instance.new("HumanoidDescription"),
			Enum.HumanoidRigType.R15
		)
	end

	for _, descendant in defaultCharacter:GetDescendants() do
		if descendant:IsA("Decal") then
			descendant.Transparency = 1
		elseif descendant:IsA("MeshPart") then
			descendant.Transparency = 0
			descendant.CanCollide = false
		elseif descendant:IsA("Motor6D") and flag then
			descendant:Destroy()
		end
	end

	return defaultCharacter
end

return RigBuilder