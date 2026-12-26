local parent = script.Parent.Parent.Parent
local CurveAnimBoneHierarchyUtils = require(parent.util.CurveAnimBoneHierarchyUtils)

local FetchCurveAnimBoneData = {}

function FetchCurveAnimBoneData.getData(instances)
	if not instances then
		return nil
	end
	if typeof(instances) ~= "table" or #instances == 0 then
		return nil
	end

	local found = false
	for _, instance in instances do
		for _, folder in instance:GetDescendants() do
			if folder:IsA("Folder") and CurveAnimBoneHierarchyUtils.isBoneFolderName(folder.Name) then
				found = true
				break
			end
		end
		if found then
			break
		end
	end

	if not found then
		return nil
	end

	return { hasBones = true }
end
return FetchCurveAnimBoneData