local AvatarCreationService = game:GetService("AvatarCreationService")

local ValidationRulesUtil = {}

ValidationRulesUtil.rigAttachmentToParentMap = {
	Head = "NeckRigAttachment",
	UpperTorso = "WaistRigAttachment",
	LowerTorso = "RootRigAttachment",
	RightHand = "RightWristRigAttachment",
	RightLowerArm = "RightElbowRigAttachment",
	RightUpperArm = "RightShoulderRigAttachment",
	LeftHand = "LeftWristRigAttachment",
	LeftLowerArm = "LeftElbowRigAttachment",
	LeftUpperArm = "LeftShoulderRigAttachment",
	RightFoot = "RightAnkleRigAttachment",
	RightLowerLeg = "RightKneeRigAttachment",
	RightUpperLeg = "RightHipRigAttachment",
	LeftFoot = "LeftAnkleRigAttachment",
	LeftLowerLeg = "LeftKneeRigAttachment",
	LeftUpperLeg = "LeftHipRigAttachment",
}

function ValidationRulesUtil:getRules()
	if not self.rules then
		self.rules = AvatarCreationService:GetValidationRules()
	end

	return self.rules
end

function ValidationRulesUtil:getBodyPartMaxTrianglesRule(key)
	return self:getRules().MeshRules.BodyPartMaxTriangles[key]
end

function ValidationRulesUtil:getMakeupRules()
	local makeupRules = self:getRules().MakeupRules
	local makeupRules2 = {}
	for k, makeupRule in makeupRules do
		if k ~= "ExcludeUVBounds" and k ~= "IncludeUVBounds" then
			makeupRules2[k] = makeupRule
		end
	end

	local assetUVBounds = {}
	for k, excludeUVBound in makeupRules.ExcludeUVBounds do
		if not assetUVBounds[k] then
			assetUVBounds[k] = {}
		end

		for _, v in excludeUVBound do
			table.insert(assetUVBounds[k], {
				isIncludeBound = false,
				MinBound = v.MinBound,
				MaxBound = v.MaxBound,
			})
		end
	end

	for k, includeUVBound in makeupRules.IncludeUVBounds do
		if not assetUVBounds[k] then
			assetUVBounds[k] = {}
		end

		table.insert(assetUVBounds[k], {
			isIncludeBound = true,
			MinBound = includeUVBound.MinBound,
			MaxBound = includeUVBound.MaxBound,
		})
	end

	makeupRules2.AssetUVBounds = assetUVBounds

	return makeupRules2
end

function ValidationRulesUtil:getAccessoryRules(dict)
	local rules = self:getRules()
	for k, accessoryRule in rules.AccessoryRules do
		local v = {
			rigidAllowed = accessoryRule.RigidAllowed,
			attachmentNames = {},
			bounds = {},
		}
		for _, attachment in accessoryRule.Attachments do
			table.insert(v.attachmentNames, attachment.Name)
			v.bounds[attachment.Name] = {
				size = attachment.Size,
				offset = attachment.Offset,
			}
		end
		dict[k] = v
	end
end

function ValidationRulesUtil:getBodyPartRules(part)
	local rules = self:getRules()
	for k, bodyPartRule in rules.BodyPartRules do
		local v = {
			isBodyPart = true,
			bounds = {},
			subParts = {},
		}
		for k2, bound in bodyPartRule.Bounds do
			v.bounds[k2] = {
				minSize = bound.MinSize,
				maxSize = bound.MaxSize,
			}
		end
		for k2, subPart in bodyPartRule.SubParts do
			local subPart2 = {
				rigAttachmentToParent = {},
				otherAttachments = {},
			}
			local rigAttachmentToParent = ValidationRulesUtil.rigAttachmentToParentMap[k2]
			for name, v2 in subPart do
				if rigAttachmentToParent == name then
					subPart2.rigAttachmentToParent = {
						name = name,
						bounds = {
							min = v2.LowerBound,
							max = v2.UpperBound,
						},
					}
				else
					subPart2.otherAttachments[name] = {
						bounds = {
							min = v2.LowerBound,
							max = v2.UpperBound,
						},
					}
				end
			end
			v.subParts[k2] = subPart2
		end
		part[k] = v
	end
end

function ValidationRulesUtil:getFullBodyRulesBounds()
	local fullBodyRulesBounds = {}
	local rules = self:getRules()
	for k, bound in rules.FullBodyRules.Bounds do
		fullBodyRulesBounds[k] = {
			minSize = bound.MinSize,
			maxSize = bound.MaxSize,
		}
	end
	return fullBodyRulesBounds
end

function ValidationRulesUtil:getLCSizeLimit(key, instance)
	local accessoryRule = ValidationRulesUtil:getRules().AccessoryRules[key]
	for _, attachment in accessoryRule.Attachments do
		if instance:FindFirstChild(attachment.Name) then
			return true, attachment.Size
		end
	end
	return false, nil
end

return ValidationRulesUtil