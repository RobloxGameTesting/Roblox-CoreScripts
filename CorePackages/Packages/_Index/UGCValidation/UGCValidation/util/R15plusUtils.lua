local Package = script.Parent.Parent
local Constants = require(Package.Constants)
local Types = require(Package.util.Types)

local R15plusUtils = {}
local jointNameWhitelist

local flags = Package.flags
local getFFlagUGCValidationAllowHRDUpload = require(flags.getFFlagUGCValidationAllowHRDUpload)
local getFFlagDebugAllowHRDUploadOnBundleBackend = require(flags.getFFlagDebugAllowHRDUploadOnBundleBackend)

local fingerFlatSuffixes = { "Index", "Middle", "Pinky", "Ring", "Thumb" }

local function buildDrdSchema(p: string)
	local drdSchema = {}

	for _, fingerFlatSuffix in fingerFlatSuffixes do
		local text = `{p}Hand{fingerFlatSuffix}`
		local text2 = `{text}1`
		local text3 = `{text}2`
		local text4 = `{text}3`
		drdSchema[text2] = {
			ClassName = "Bone",
			_children = {
				[text3] = {
					ClassName = "Bone",
					_children = {
						[text4] = { ClassName = "Bone" },
					},
				},
			},
		}
	end

	return drdSchema
end

local v = {
	HeadBase = {
		ClassName = "Bone",
		_children = {
			FaceCenterAttachment = { ClassName = "Attachment" },
			FaceFrontAttachment = { ClassName = "Attachment" },
			HairAttachment = { ClassName = "Attachment" },
			HatAttachment = { ClassName = "Attachment" },
		},
	},
}

local v2 = {
	Spine = {
		ClassName = "Bone",
		_children = {
			Chest = {
				ClassName = "Bone",
				_children = {
					BodyBackAttachment = { ClassName = "Attachment" },
					BodyFrontAttachment = { ClassName = "Attachment" },
					NeckRigAttachment = { ClassName = "Attachment" },
					NeckAttachment = { ClassName = "Attachment" },
					LeftClavicle = {
						ClassName = "Bone",
						_children = {
							LeftCollarAttachment = { ClassName = "Attachment" },
							LeftShoulderRigAttachment = { ClassName = "Attachment" },
						},
					},

					RightClavicle = {
						ClassName = "Bone",
						_children = {
							RightCollarAttachment = { ClassName = "Attachment" },
							RightShoulderRigAttachment = { ClassName = "Attachment" },
						},
					},
				},
			},
		},
	},
}

local v3 = {
	LeftToeBase = { ClassName = "Bone" },
}

local v4 = {
	RightToeBase = { ClassName = "Bone" },
}

local drdSchema = buildDrdSchema("Left")
local drdSchema2 = buildDrdSchema("Right")

R15plusUtils.JointRotationName = "JointRotation"

local currentIsBackendBundleUpload = false

function R15plusUtils.setIsBackendBundleUpload(isBackendBundleUpload: boolean)
	currentIsBackendBundleUpload = isBackendBundleUpload
end

function R15plusUtils.checkFlagEnabledForAllowHrd(): boolean
	if getFFlagUGCValidationAllowHRDUpload() then
		return true
	end

	if getFFlagDebugAllowHRDUploadOnBundleBackend() and currentIsBackendBundleUpload then
		return true
	end

	return false
end

local jointLabels
local jointLabels2

function R15plusUtils.getHrdJointLabels()
	if jointLabels == nil then
		jointLabels = Instance.new("HumanoidRigDescription"):GetJointLabels()
	end
	return jointLabels
end

function R15plusUtils.getDrdJointLabels()
	if jointLabels2 == nil then
		jointLabels2 = Instance.new("DigitsRigDescription"):GetJointLabels()
	end
	return jointLabels2
end

function R15plusUtils.getJointNameWhitelist()
	if jointNameWhitelist ~= nil then
		return jointNameWhitelist
	end

	jointNameWhitelist = {}
	for k, _ in Constants.R15_STANDARD_JOINT_NAMES do
		jointNameWhitelist[k] = true
	end

	for _, hrdJointLabel in R15plusUtils.getHrdJointLabels() do
		jointNameWhitelist[hrdJointLabel.Name] = true
	end

	for _, drdJointLabel in R15plusUtils.getDrdJointLabels() do
		jointNameWhitelist[`LeftHand{drdJointLabel.Name}`] = true
		jointNameWhitelist[`RightHand{drdJointLabel.Name}`] = true
	end

	return jointNameWhitelist
end

function R15plusUtils.getNameWhitelistOfClassInSchema(children, className: string)
	local nameWhitelistOfClassInSchema = {}
	for k, child in children do
		if child.ClassName == className then
			nameWhitelistOfClassInSchema[k] = true
		end

		if child._children ~= nil then
			for k2, v in R15plusUtils.getNameWhitelistOfClassInSchema(child._children, className) do
				nameWhitelistOfClassInSchema[k2] = v
			end
		end
	end

	return nameWhitelistOfClassInSchema
end

function R15plusUtils.getSchemaFlatHierarchyList(children, p)
	local schemaFlatHierarchyList = {}
	for k, child in children do
		local clone = table.clone(p)
		table.insert(clone, k)

		schemaFlatHierarchyList[k] = {
			ClassName = child.ClassName,
			path = clone,
		}

		if child._children ~= nil then
			for k2, schemaFlatHierarchy in R15plusUtils.getSchemaFlatHierarchyList(child._children, clone) do
				schemaFlatHierarchyList[k2] = schemaFlatHierarchy
			end
		end
	end

	return schemaFlatHierarchyList
end

function R15plusUtils.getFingerFlatSuffixes()
	return fingerFlatSuffixes
end

function R15plusUtils.getDrdSchema(kind: string)
	if kind == "Left" then
		return drdSchema
	elseif kind == "Right" then
		return drdSchema2
	end
	error("Invalid side: " .. kind)
end

function R15plusUtils.getAvatarBoneSchema(kind: string)
	if kind == "Head" then
		return v
	elseif kind == "UpperTorso" then
		return v2
	elseif kind == "LeftFoot" then
		return v3
	elseif kind == "RightFoot" then
		return v4
	elseif kind == "LeftHand" then
		return drdSchema
	elseif kind == "RightHand" then
		return drdSchema2
	end

	return {}
end

return R15plusUtils