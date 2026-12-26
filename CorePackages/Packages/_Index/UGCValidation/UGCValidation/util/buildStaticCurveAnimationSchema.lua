local Package = script.Parent.Parent

local AssetCalculator = require(Package.util.AssetCalculator)
local R15plusUtils = require(Package.util.R15plusUtils)

local names = {
	"ChinRaiserUpperLip",
	"ChinRaiser",
	"FlatPucker",
	"Funneler",
	"LowerLipSuck",
	"LipPresser",
	"LipsTogether",
	"MouthLeft",
	"MouthRight",
	"Pucker",
	"UpperLipSuck",
	"LeftCheekPuff",
	"LeftDimpler",
	"LeftLipCornerDown",
	"LeftLowerLipDepressor",
	"LeftLipCornerPuller",
	"LeftLipStretcher",
	"LeftUpperLipRaiser",
	"RightCheekPuff",
	"RightDimpler",
	"RightLipCornerDown",
	"RightLowerLipDepressor",
	"RightLipCornerPuller",
	"RightLipStretcher",
	"RightUpperLipRaiser",
	"JawDrop",
	"JawLeft",
	"JawRight",
	"Corrugator",
	"LeftBrowLowerer",
	"LeftOuterBrowRaiser",
	"LeftNoseWrinkler",
	"LeftInnerBrowRaiser",
	"RightBrowLowerer",
	"RightOuterBrowRaiser",
	"RightInnerBrowRaiser",
	"RightNoseWrinkler",
	"EyesLookDown",
	"EyesLookLeft",
	"EyesLookUp",
	"EyesLookRight",
	"LeftCheekRaiser",
	"LeftEyeUpperLidRaiser",
	"LeftEyeClosed",
	"RightCheekRaiser",
	"RightEyeUpperLidRaiser",
	"RightEyeClosed",
	"TongueDown",
	"TongueOut",
	"TongueUp",
}

local v = {
	Head = { "Spine", "Chest" },
	LeftUpperArm = { "Spine", "Chest", "LeftClavicle" },
	RightUpperArm = { "Spine", "Chest", "RightClavicle" },
}

local function buildPositionCurveSchema()
	return {
		ClassName = "Vector3Curve",
		Name = "Position",
		_optional = true,
		_children = {
			{ ClassName = "FloatCurve", Name = "X", _optional = true },
			{ ClassName = "FloatCurve", Name = "Y", _optional = true },
			{ ClassName = "FloatCurve", Name = "Z", _optional = true },
		},
	}
end

local function buildRotationCurveSchema()
	return {
		ClassName = "EulerRotationCurve",
		Name = "Rotation",
		_optional = true,
		_children = {
			{ ClassName = "FloatCurve", Name = "X", _optional = true },
			{ ClassName = "FloatCurve", Name = "Y", _optional = true },
			{ ClassName = "FloatCurve", Name = "Z", _optional = true },
		},
	}
end

local function buildFaceControlsSchema()
	local children = {}
	for _, name in names do
		table.insert(children, {
			ClassName = "FloatCurve",
			Name = name,
			_optional = true,
		})
	end
	return {
		ClassName = "Folder",
		Name = "FaceControls",
		_optional = true,
		_children = children,
	}
end

local function convertBoneSchemaToChildren(avatarBoneSchema, byName)
	local boneSchemaToChildren = {}
	for name, item in avatarBoneSchema do
		if item.ClassName ~= "Bone" then
			continue
		end

		local children = {}

		table.insert(children, buildPositionCurveSchema())
		table.insert(children, buildRotationCurveSchema())

		if item._children then
			local boneSchemaToChildren2 = convertBoneSchemaToChildren(item._children, byName)
			for _, boneSchemaToChild in boneSchemaToChildren2 do
				table.insert(children, boneSchemaToChild)
			end
		end

		if byName and byName[name] then
			for _, child in byName[name] do
				table.insert(children, child)
			end
		end

		table.insert(boneSchemaToChildren, {
			ClassName = "Folder",
			Name = name,
			_optional = true,
			_children = children,
		})
	end
	return boneSchemaToChildren
end

local function fn(name: string, keys)
	local children = {}

	table.insert(children, buildPositionCurveSchema())
	table.insert(children, buildRotationCurveSchema())

	local bodyPartsToParents = AssetCalculator.getBodyPartsToParents()
	local dict = {}

	for _, key in keys do
		local keys2 = {}
		for key2, bodyPartsToParent in bodyPartsToParents do
			if bodyPartsToParent == key then
				table.insert(keys2, key2)
			end
		end
		dict[key] = fn(key, keys2)
	end

	for _, key in keys do
		table.insert(children, dict[key])
	end

	local avatarBoneSchema = R15plusUtils.getAvatarBoneSchema(name)
	if next(avatarBoneSchema) ~= nil then
		local dict2 = {}
		if name == "UpperTorso" then
			for k, keys2 in v do
				if dict[k] then
					for _, key in keys2 do
						if not dict2[key] then
							dict2[key] = {}
						end
						table.insert(dict2[key], dict[k])
					end
				end
			end
		end

		local boneSchemaToChildren = convertBoneSchemaToChildren(avatarBoneSchema, dict2)
		for _, boneSchemaToChild in boneSchemaToChildren do
			table.insert(children, boneSchemaToChild)
		end
	end

	if name == "Head" then
		table.insert(children, buildFaceControlsSchema())
	end

	return {
		ClassName = "Folder",
		Name = name,
		_optional = true,
		_children = children,
	}
end

local function buildSchema()
	local bodyPartsToParents = AssetCalculator.getBodyPartsToParents()

	local keys = {}
	for key, bodyPartsToParent in bodyPartsToParents do
		if bodyPartsToParent == "LowerTorso" then
			table.insert(keys, key)
		end
	end

	local result = fn("LowerTorso", keys)

	local folder = {
		ClassName = "Folder",
		Name = "HumanoidRootPart",
		_children = { result },
	}

	return {
		ClassName = "CurveAnimation",
		_children = {
			{ ClassName = "AnimationRigData" },

			{
				ClassName = "MarkerCurve",
				_optional = true,
			},
			folder,
		},
	}
end

local schema = buildSchema()

return schema