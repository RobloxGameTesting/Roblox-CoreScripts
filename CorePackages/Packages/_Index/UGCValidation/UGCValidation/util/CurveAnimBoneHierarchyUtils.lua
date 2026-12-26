local parent = script.Parent.Parent

local R15plusUtils = require(parent.util.R15plusUtils)

local CurveAnimBoneHierarchyUtils = {}

local list = { "Head", "UpperTorso", "LeftFoot", "RightFoot", "LeftHand", "RightHand" }

local v
local v2
local currentSet

local function ensureCaches()
	if currentSet then
		return
	end

	local set = {}
	local dict = {}
	local dict2 = {}

	local function traverse(avatarBoneSchema, key: string?, key2: string)
		for k, item in avatarBoneSchema do
			if item.ClassName ~= "Bone" then
				continue
			end

			set[k] = true

			if key == nil then
				if not dict[key2] then
					dict[key2] = {}
				end
				table.insert(dict[key2], k)
			else
				if not dict2[key] then
					dict2[key] = {}
				end
				table.insert(dict2[key], k)
			end

			if item._children then
				traverse(item._children, k, key2)
			end
		end
	end

	for _, item in list do
		local avatarBoneSchema = R15plusUtils.getAvatarBoneSchema(item)
		traverse(avatarBoneSchema, nil, item)
	end

	v = dict
	v2 = dict2
	currentSet = set
end

function CurveAnimBoneHierarchyUtils.hasBoneFolders(instance): boolean
	for _, folder in instance:GetDescendants() do
		if folder:IsA("Folder") and CurveAnimBoneHierarchyUtils.isBoneFolderName(folder.Name) then
			return true
		end
	end
	return false
end

function CurveAnimBoneHierarchyUtils.isBoneFolderName(name: string): boolean
	ensureCaches()
	return currentSet[name] == true
end

function CurveAnimBoneHierarchyUtils.getRootBoneNamesForBodyPart(key: string)
	ensureCaches()
	return v[key] or {}
end

function CurveAnimBoneHierarchyUtils.getChildBoneNames(key: string)
	ensureCaches()
	return v2[key] or {}
end

return CurveAnimBoneHierarchyUtils