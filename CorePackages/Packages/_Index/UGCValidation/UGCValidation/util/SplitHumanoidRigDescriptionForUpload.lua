local parent = script.Parent.Parent
local Constants = require(parent.Constants)

local SplitHumanoidRigDescriptionForUpload = {}

function SplitHumanoidRigDescriptionForUpload.fixUploadInstance(instance)
	local humanoidRigDescription = instance:FindFirstChildWhichIsA("HumanoidRigDescription")
	if not humanoidRigDescription then
		return
	end

	for _, childName in Constants.R15_BODY_PARTS do
		local child = instance:FindFirstChild(childName)
		if child then
			local humanoidRigDescription2
			local humanoidRigDescription3 = child:FindFirstChildWhichIsA("HumanoidRigDescription")
			if humanoidRigDescription3 == nil then
				humanoidRigDescription2 = Instance.new("HumanoidRigDescription")
				humanoidRigDescription2.Parent = child
			else
				humanoidRigDescription2 = humanoidRigDescription3
			end

			if child.Name == "LowerTorso" then
				humanoidRigDescription2.OriginOffset = humanoidRigDescription.OriginOffset
			end

			for _, containedJointLabel in humanoidRigDescription2:GetContainedJointLabels(childName) do
				local joint = humanoidRigDescription:GetJoint(containedJointLabel)
				if not joint then
					continue
				end

				if joint:IsA("AnimationConstraint") then
					if joint.Attachment0 and joint.Attachment0:IsDescendantOf(child) then
						humanoidRigDescription2:SetJoint(containedJointLabel, joint.Attachment0)
					elseif joint.Attachment1 and joint.Attachment1:IsDescendantOf(child) then
						humanoidRigDescription2:SetJoint(containedJointLabel, joint.Attachment1)
					else
						continue
					end
				else
					humanoidRigDescription2:SetJoint(containedJointLabel, joint)
				end

				humanoidRigDescription2:SetTposeAdjustment(
					containedJointLabel,
					humanoidRigDescription:GetTposeAdjustment(containedJointLabel)
				)
				humanoidRigDescription2:SetJointSize(
					containedJointLabel,
					humanoidRigDescription:GetJointSize(containedJointLabel)
				)
				humanoidRigDescription2:SetJointRangeMin(
					containedJointLabel,
					humanoidRigDescription:GetJointRangeMin(containedJointLabel)
				)
				humanoidRigDescription2:SetJointRangeMax(
					containedJointLabel,
					humanoidRigDescription:GetJointRangeMax(containedJointLabel)
				)
			end
		end
	end

	local leftHand = instance:FindFirstChild("LeftHand")
	local rightHand = instance:FindFirstChild("RightHand")
	for _, digitsRigDescription in humanoidRigDescription:GetChildren() do
		if digitsRigDescription:IsA("DigitsRigDescription") then
			if digitsRigDescription.Side == Enum.DigitsRigDescriptionSide.Left and leftHand then
				digitsRigDescription:Clone().Parent = leftHand
			elseif digitsRigDescription.Side == Enum.DigitsRigDescriptionSide.Right and rightHand then
				digitsRigDescription:Clone().Parent = rightHand
			end
		end
	end
end

return SplitHumanoidRigDescriptionForUpload