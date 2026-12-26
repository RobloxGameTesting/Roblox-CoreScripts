local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local BoundsCalculator = require(Package.util.BoundsCalculator)

local getFFlagUGCValidateNoMeshBelowFeet = require(Package.flags.getFFlagUGCValidateNoMeshBelowFeet)

game:DefineFastString("UGCValidateMaxMeshBelowFeet", "0.1")

local NoMeshBelowFeet = {}

NoMeshBelowFeet.categories = { ValidationEnums.UploadCategory.FULL_BODY }
NoMeshBelowFeet.requiredData = {
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.renderMeshesData,
}
NoMeshBelowFeet.fflag = getFFlagUGCValidateNoMeshBelowFeet
NoMeshBelowFeet.expectedFailures = {}

local list = {
	Constants.NAMED_R15_BODY_PARTS.LeftUpperLeg,
	Constants.NAMED_R15_BODY_PARTS.LeftLowerLeg,
	Constants.NAMED_R15_BODY_PARTS.LeftFoot,
	Constants.NAMED_R15_BODY_PARTS.RightUpperLeg,
	Constants.NAMED_R15_BODY_PARTS.RightLowerLeg,
	Constants.NAMED_R15_BODY_PARTS.RightFoot,
}

local partNames = {
	Constants.NAMED_R15_BODY_PARTS.Head,
	Constants.NAMED_R15_BODY_PARTS.UpperTorso,
	Constants.NAMED_R15_BODY_PARTS.LowerTorso,
	Constants.NAMED_R15_BODY_PARTS.LeftUpperArm,
	Constants.NAMED_R15_BODY_PARTS.LeftLowerArm,
	Constants.NAMED_R15_BODY_PARTS.LeftHand,
	Constants.NAMED_R15_BODY_PARTS.RightUpperArm,
	Constants.NAMED_R15_BODY_PARTS.RightLowerArm,
	Constants.NAMED_R15_BODY_PARTS.RightHand,
}

local function getMeshBottom(dict, key: string) -- 2 equivalent calls inferred from this helper
	local entry = dict[key]
	local minMeshCorner = entry and entry.boundsData.minMeshCorner
	return if minMeshCorner then minMeshCorner.Y else nil
end

function NoMeshBelowFeet.run(call, p)
	local partsByName = {}
	for _, part in p.rootInstance:GetChildren() do
		if part:IsA("MeshPart") then
			partsByName[part.Name] = part
		end
	end

	local individualFullBodyPartsDataFromData, _, v = BoundsCalculator.calculateIndividualFullBodyPartsDataFromData(
		partsByName,
		p.renderMeshesData
	)
	if not individualFullBodyPartsDataFromData then
		call:fetchError("Failed to calculate full body part bounds")
		return
	end

	local minMeshBottom
	for _, item in list do
		local meshBottom = getMeshBottom(v, item) -- inferred equivalent call
		if meshBottom and (minMeshBottom == nil or meshBottom < minMeshBottom) then
			minMeshBottom = meshBottom
		end
	end
	if minMeshBottom == nil then
		return
	end

	local ugcValidateMaxMeshBelowFeet = tonumber(game:GetFastString("UGCValidateMaxMeshBelowFeet"))
	for _, partName in partNames do
		local meshBottom = getMeshBottom(v, partName) -- inferred equivalent call
		if meshBottom == nil then
			continue
		end

		local difference = minMeshBottom - meshBottom
		if difference > ugcValidateMaxMeshBelowFeet then
			call:fail(ErrorSourceStrings.Keys.NoMeshBelowFeet_PartBelowFeet, {
				partName = partName,
				distance = string.format("%.2f", difference),
				maxDistance = string.format("%.2f", ugcValidateMaxMeshBelowFeet),
			}, partsByName[partName])
		end
	end
end

return NoMeshBelowFeet