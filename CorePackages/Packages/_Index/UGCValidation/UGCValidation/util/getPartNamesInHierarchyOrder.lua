local function getPartNamesInHierarchyOrder(assetType)
	if Enum.AssetType.LeftArm == assetType then
		return { "LeftUpperArm", "LeftLowerArm", "LeftHand" }
	elseif Enum.AssetType.RightArm == assetType then
		return { "RightUpperArm", "RightLowerArm", "RightHand" }
	elseif Enum.AssetType.LeftLeg == assetType then
		return { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" }
	elseif Enum.AssetType.RightLeg == assetType then
		return { "RightUpperLeg", "RightLowerLeg", "RightFoot" }
	elseif Enum.AssetType.DynamicHead == assetType then
		return { "Head" }
	elseif Enum.AssetType.Torso == assetType then
		return { "LowerTorso", "UpperTorso" }
	end
	assert(false, "Invalid asset type")
	return {}
end

return getPartNamesInHierarchyOrder