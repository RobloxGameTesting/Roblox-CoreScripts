local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local getDiffBetweenOrientations = require(Package.util.getDiffBetweenOrientations)
local floatEquals = require(Package.util.floatEquals)
local valueToString = require(Package.util.valueToString)
local R15plusUtils = require(Package.util.R15plusUtils)
local getAttachmentCFrameInPartSpace = require(Package.util.getAttachmentCFrameInPartSpace)
local AttachmentRotationFInts = require(Package.util.AttachmentRotationFInts)

local defineFastFlag = game:DefineFastFlag("UGCValidateRigAttachmentRotationUsesDiff", false)

local thresholdGetters = AttachmentRotationFInts.thresholdGetters

local cframe = CFrame.new(Vector3.zero, Vector3.new(0, 0, -1)) * CFrame.fromEulerAnglesXYZ(math.rad(-90), 0, 0)

local AttachmentOrientationsValid = {
	categories = {
		ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
		ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	},
	requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.uploadEnum,
	},
	expectedFailures = {},
}
local function expectedGripAttCFrameRotation(rootInstance, assetType): CFrame
	local text = assetType == Enum.AssetType.RightArm and "Right" or "Left"

	local child = rootInstance:FindFirstChild(text .. "LowerArm")
	local rootInstanceChild = rootInstance:FindFirstChild(text .. "Hand")
	if not child or not rootInstanceChild then
		return CFrame.identity
	end

	local child2 = child:FindFirstChild(
		text .. "ElbowRigAttachment",
		R15plusUtils.checkFlagEnabledForAllowHrd()
	)
	local child3 = child:FindFirstChild(
		text .. "WristRigAttachment",
		R15plusUtils.checkFlagEnabledForAllowHrd()
	)

	local child4 = rootInstanceChild:FindFirstChild(
		text .. "WristRigAttachment",
		R15plusUtils.checkFlagEnabledForAllowHrd()
	)

	local child5 = rootInstanceChild:FindFirstChild(
		text .. "GripAttachment",
		R15plusUtils.checkFlagEnabledForAllowHrd()
	)
	if not (child2 and child3 and child4 and child5) then
		return CFrame.identity
	end

	local attachmentCFrameInPartSpace = getAttachmentCFrameInPartSpace(child4)

	local product = attachmentCFrameInPartSpace * getAttachmentCFrameInPartSpace(child3):Inverse()
	local product2 = product * getAttachmentCFrameInPartSpace(child2)
	local offset = attachmentCFrameInPartSpace.Position - product2.Position

	local unit = Vector3.new(offset.X, math.max(0, -offset.Y), 0).Unit
	local rz = math.pi / 2 - math.acos(unit.X)

	local cframe2 = CFrame.fromEulerAnglesXYZ(0, 0, rz)
	return cframe2 * cframe.Rotation
end

function AttachmentOrientationsValid.run(call, p)
	local rootInstance = p.rootInstance
	local assetType = p.uploadEnum.assetType

	for _, descendant in rootInstance:GetDescendants() do
		if descendant.ClassName ~= "Attachment" then
			continue
		end

		local isRigAttachment = string.sub(descendant.Name, -13) == "RigAttachment"
		local isGripAttachment = string.sub(descendant.Name, -14) == "GripAttachment"

		if isRigAttachment then
			local v

			if defineFastFlag then
				v = getDiffBetweenOrientations(CFrame.identity, getAttachmentCFrameInPartSpace(descendant)) > thresholdGetters.RigAttachment()
			else
				local rx, ry, rz = getAttachmentCFrameInPartSpace(descendant):ToOrientation()
				v = not floatEquals(rx, 0) or not floatEquals(ry, 0) or not floatEquals(rz, 0)
			end
			if v then
				call:fail(ErrorSourceStrings.Keys.AttachmentOrientationRigRotated, {
					InstancePath = descendant:GetFullName(),
				})
			end
		elseif thresholdGetters[descendant.Name] ~= nil then
			local cframe = CFrame.new()
			if
				isGripAttachment
				and assetType
				and (assetType == Enum.AssetType.RightArm or assetType == Enum.AssetType.LeftArm)
			then
				cframe = expectedGripAttCFrameRotation(rootInstance, assetType)
			end

			if getDiffBetweenOrientations(cframe, getAttachmentCFrameInPartSpace(descendant)) > thresholdGetters[descendant.Name]() then
				local vector3 = Vector3.new(cframe:ToOrientation())
				vector3 = Vector3.new(
					math.deg(vector3.X),
					math.deg(vector3.Y),
					math.deg(vector3.Z)
				)

				call:fail(ErrorSourceStrings.Keys.AttachmentOrientationDeviation, {
					InstancePath = descendant:GetFullName(),
					ExpectedOrientation = valueToString(vector3),
					MaxDeviation = tostring(thresholdGetters[descendant.Name]()),
				})
			end
		end
	end
end

return AttachmentOrientationsValid