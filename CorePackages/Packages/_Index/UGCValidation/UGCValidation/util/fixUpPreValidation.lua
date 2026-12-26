local Package = script.Parent.Parent

local getEngineFeatureEngineSplitHumanoidRigDescriptionInUpload = require(Package.flags.getEngineFeatureEngineSplitHumanoidRigDescriptionInUpload)

local getFFlagUGCValidationStripAccessoryHandleAttributes = require(Package.flags.getFFlagUGCValidationStripAccessoryHandleAttributes)
local SplitHumanoidRigDescriptionForUpload = require(Package.util.SplitHumanoidRigDescriptionForUpload)

local function fixUpPreValidation(descendant)
	descendant = descendant:Clone()

	if getEngineFeatureEngineSplitHumanoidRigDescriptionInUpload() then
		SplitHumanoidRigDescriptionForUpload.fixUploadInstance(descendant)
	end

	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	for _, descendant2 in descendants do
		if
			descendant2.Parent ~= nil
			and (
				descendant2:IsA("Motor6D")
				or descendant2.Name == "OriginalSize"
				or descendant2.Name == "OriginalPosition"
				or descendant2:IsA("Weld") and descendant2.Name == "AccessoryWeld"
				or getEngineFeatureEngineSplitHumanoidRigDescriptionInUpload()
					and (descendant2:IsA("Constraint") or descendant2:isA("NoCollisionConstraint"))
			)
		then
			descendant2:Destroy()
		else
			if descendant2:IsA("BasePart") then
				descendant2.Velocity = Vector3.zero
				descendant2.RotVelocity = Vector3.zero
			end

			local isAccessory = if descendant2.Parent then descendant2.Parent:IsA("Accessory") else false

			if
				descendant2:IsA("MeshPart")
				and not isAccessory
				and descendant2.TextureID == ""
				and not descendant2:FindFirstChildWhichIsA("SurfaceAppearance")
			then
				local surfaceAppearance = Instance.new("SurfaceAppearance")
				surfaceAppearance.Parent = descendant2
			end

			if
				getFFlagUGCValidationStripAccessoryHandleAttributes()
				and (descendant2:IsA("MeshPart") or descendant2:IsA("Part"))
				and descendant2.Name == "Handle"
				and isAccessory
			then
				for attributeName in descendant2:GetAttributes() do
					descendant2:SetAttribute(attributeName, nil)
				end
			end
		end
	end

	return descendant
end

return fixUpPreValidation