local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local AvatarExperienceModel = require(parent.AvatarExperienceModel)

local FocusType = AvatarExperienceModel.Enums.FocusType

local v = {
	[FocusType.Legs] = { "RightUpperLeg", "LeftUpperLeg", "RightLowerLeg", "LeftLowerLeg", "RightFoot", "LeftFoot" },
	[FocusType.Face] = { "Head" },
	[FocusType.Arms] = {
		"UpperTorso",
		"RightUpperArm",
		"LeftUpperArm",
		"RightLowerArm",
		"LeftLowerArm",
		"RightHand",
		"LeftHand",
	},
	[FocusType.Head] = { "Head" },
	[FocusType.Neck] = { "Head", "UpperTorso" },
	[FocusType.Waist] = { "LowerTorso", "RightUpperLeg", "LeftUpperLeg" },
	[FocusType.Shoulders] = { "Head", "RightUpperArm", "LeftUpperArm" },
}

local v2 = {
	[FocusType.Legs] = { "Right Leg", "Left Leg" },
	[FocusType.Face] = { "Head" },
	[FocusType.Arms] = { "Torso", "Right Arm", "Left Arm" },
	[FocusType.Head] = { "Head" },
	[FocusType.Neck] = { "Head", "Torso" },
	[FocusType.Waist] = { "Torso", "Right Leg", "Left Leg" },
	[FocusType.Shoulders] = { "Head", "Right Arm", "Left Arm" },
}

local function getFocusParts(instance, humanoidRigType, key: string)
	local childNames = if humanoidRigType == Enum.HumanoidRigType.R6 then v2 else v
	local childName = childNames[key] or {}
	local parts = {}
	for _, childName2 in childName do
		local part = instance:FindFirstChild(childName2)
		if part and part:IsA("BasePart") then
			table.insert(parts, part)
		end
	end
	return parts
end

return { getFocusParts = getFocusParts }