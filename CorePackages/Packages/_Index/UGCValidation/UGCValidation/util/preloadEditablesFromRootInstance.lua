local UGCValidationService = game:GetService("UGCValidationService")
local nameSet = {
	MeshId = true,
	CageMeshId = true,
	ReferenceMeshId = true,
}

local nameSet2 = {
	TextureId = true,
	ColorMap = true,
	MetalnessMap = true,
	NormalMap = true,
	RoughnessMap = true,
	EmissiveMask = true,
}

local function preloadEditablesFromRootInstance(descendant)
	local editableMeshFromBinaryStringRobloxOnlies = {}
	local editableImageFromBinaryStringRobloxOnlies = {}
	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	for _, binaryStringValue in descendants do
		if binaryStringValue:IsA("BinaryStringValue") and nameSet[binaryStringValue.Name] then
			editableMeshFromBinaryStringRobloxOnlies[binaryStringValue.Parent[binaryStringValue.Name]] = UGCValidationService:CreateEditableMeshFromBinaryStringRobloxOnly(binaryStringValue)
		elseif binaryStringValue:IsA("BinaryStringValue") and nameSet2[binaryStringValue.Name] then
			editableImageFromBinaryStringRobloxOnlies[binaryStringValue.Parent[binaryStringValue.Name]] = UGCValidationService:CreateEditableImageFromBinaryStringRobloxOnly(binaryStringValue)
		end
	end

	return editableMeshFromBinaryStringRobloxOnlies, editableImageFromBinaryStringRobloxOnlies
end

return preloadEditablesFromRootInstance