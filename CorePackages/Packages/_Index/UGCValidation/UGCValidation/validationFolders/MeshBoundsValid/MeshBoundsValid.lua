local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent.Parent

local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getAccessoryScale = require(Package.util.getAccessoryScale)
local getAttachment = require(Package.util.getAttachment)
local getMeshMinMax = require(Package.util.getMeshMinMax)
local isMeshPartAccessory = require(Package.util.isMeshPartAccessory)
local valueToString = require(Package.util.valueToString)
local getFFlagUGCValidateMeshMaxScale = require(Package.flags.getFFlagUGCValidateMeshMaxScale)
local getFFlagUGCValidateMeshScaleErrorMessage = require(Package.flags.getFFlagUGCValidateMeshScaleErrorMessage)

local getFIntUGCValidateMeshCenteringHundredsThreshold = require(Package.flags.getFIntUGCValidateMeshCenteringHundredsThreshold)

local defineFastFlag = game:DefineFastFlag("LegacyAccessoryCheckAvatarPartScaleType", false)

local defineFastFlag2 = game:DefineFastFlag("MeshpartAccessoryCheckAvatarPartScaleType", false)

local defineFastInt = game:DefineFastInt("UGCValidationScaleMinimumThousandths", 10)
local defineFastInt2 = game:DefineFastInt("FIntUGCValidationScaleMaximumThousandths", 10000)

local MeshBoundsValid = {
	categories = {
		ValidationEnums.UploadCategory.LAYERED_CLOTHING,
		ValidationEnums.UploadCategory.EYEBROW_EYELASH,
		ValidationEnums.UploadCategory.RIGID_ACCESSORY,
	},
	requiredData = { ValidationEnums.SharedDataMember.renderMeshesData },
	expectedFailures = {},
}
local function pointInBounds(worldPoint: Vector3, cframe: CFrame, size: Vector3): boolean
	local localPoint = cframe:PointToObjectSpace(worldPoint)
	return localPoint.X >= -size.X / 2
		and localPoint.X <= size.X / 2
		and localPoint.Y >= -size.Y / 2
		and localPoint.Y <= size.Y / 2
		and localPoint.Z >= -size.Z / 2
		and localPoint.Z <= size.Z / 2
end

local function truncate(x: number): number -- 6 equivalent calls inferred from this helper
	return math.floor(x * 100) / 100
end

function MeshBoundsValid.run(call, data)
	local rootInstance = data.rootInstance
	local assetType = data.uploadEnum.assetType
	local isBackend = data.consumerConfig.validationEnv == ValidationEnums.ValidationEnv.Backend

	local entry = Constants.ASSET_TYPE_INFO[assetType]
	if not entry then
		return
	end

	local handle = rootInstance:FindFirstChild("Handle")
	if not handle then
		return
	end

	local renderMeshesDataHandle = data.renderMeshesData.Handle
	if not renderMeshesDataHandle then
		return
	end

	local attachment = getAttachment(handle, entry.attachmentNames)
	if not attachment then
		return
	end

	local bound = entry.bounds[attachment.Name]
	if not bound then
		return
	end

	local scale = renderMeshesDataHandle.scale
	local size = bound.size
	local position = bound.offset or Vector3.zero

	if data.uploadCategory == ValidationEnums.UploadCategory.RIGID_ACCESSORY then
		local defineFastFlag3 = if isMeshPartAccessory(rootInstance) then defineFastFlag2 else defineFastFlag

		if defineFastFlag3 and handle:FindFirstChild("AvatarPartScaleType") then
			local accessoryScale = getAccessoryScale(handle, attachment)
			size /= accessoryScale
			position = if bound.offset then bound.offset / accessoryScale else Vector3.zero
		end
	end

	local cframe = handle.CFrame * attachment.CFrame * CFrame.new(position)

	if
		handle.Position.X > 10000
		or handle.Position.X < -10000
		or handle.Position.Y > 10000
		or handle.Position.Y < -10000
		or handle.Position.Z > 10000
		or handle.Position.Z < -10000
	then
		call:fail(ErrorSourceStrings.Keys.MeshGeometry_PositionOutOfBounds, {})
		return
	end

	if
		cframe.Position.X > 10000
		or cframe.Position.X < -10000
		or cframe.Position.Y > 10000
		or cframe.Position.Y < -10000
		or cframe.Position.Z > 10000
		or cframe.Position.Z < -10000
	then
		call:fail(ErrorSourceStrings.Keys.MeshGeometry_PositionOutOfBounds, {})
		return
	end

	if scale.X < defineFastInt / 1000 or scale.Y < defineFastInt / 1000 or scale.Z < defineFastInt / 1000 then
		local min = math.min(scale.X, scale.Y, scale.Z)

		if not getFFlagUGCValidateMeshScaleErrorMessage() or min ~= min then
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_ScaleTooSmall, {})
		elseif min <= 0 then
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_ScaleNotPositive, {
				meshName = handle:GetFullName(),
			})
		else
			local v = defineFastInt / 10
			local clamped = math.clamp(math.round(min * 10000) / 100, 0.01, v - 0.01)
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_ScaleBelowMinimum, {
				meshName = handle:GetFullName(),
				scalePercent = valueToString(clamped),
				minScalePercent = valueToString(v),
			})
		end
		return
	end

	if
		getFFlagUGCValidateMeshMaxScale()
		and (scale.X > defineFastInt2 / 1000 or scale.Y > defineFastInt2 / 1000 or scale.Z > defineFastInt2 / 1000)
	then
		local max = math.max(scale.X, scale.Y, scale.Z)

		if getFFlagUGCValidateMeshScaleErrorMessage() and max < math.huge then
			local v = defineFastInt2 / 1000
			local max2 = math.max(math.round(max * 100) / 100, v + 0.01)
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_ScaleAboveMaximum, {
				meshName = handle:GetFullName(),
				scaleMultiple = valueToString(max2),
				maxScaleMultiple = valueToString(v),
			})
		else
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_ScaleTooLarge, { meshName = handle.Name })
		end
		return
	end

	local editableMeshVerts = UGCValidationService:GetEditableMeshVerts(renderMeshesDataHandle.editable)

	for _, editableMeshVert in pairs(editableMeshVerts) do
		local worldPoint = handle.CFrame:PointToWorldSpace(editableMeshVert * scale)
		if not pointInBounds(worldPoint, cframe, size) then
			call:fail(ErrorSourceStrings.Keys.MeshGeometry_ExceedsBounds, {
				meshName = rootInstance.Name,
				assetTypeName = assetType.Name,
				maxSizeX = string.format("%.2f", truncate(size.X)), -- inferred equivalent call
				maxSizeY = string.format("%.2f", truncate(size.Y)), -- inferred equivalent call
				maxSizeZ = string.format("%.2f", truncate(size.Z)), -- inferred equivalent call
			})
			return
		end
	end

	local rotation = attachment.CFrame.Rotation
	local abs = (rotation * handle.Size):Abs()

	if not (abs.X <= size.X and abs.Y <= size.Y and abs.Z <= size.Z) then
		call:fail(ErrorSourceStrings.Keys.MeshGeometry_ExceedsBounds, {
			meshName = handle:GetFullName(),
			assetTypeName = assetType.Name,
			maxSizeX = string.format("%.2f", truncate(size.X)), -- inferred equivalent call
			maxSizeY = string.format("%.2f", truncate(size.Y)), -- inferred equivalent call
			maxSizeZ = string.format("%.2f", truncate(size.Z)), -- inferred equivalent call
		})
		return
	end

	if data.consumerConfig.consumerEnv ~= ValidationEnums.ConsumerEnv.IEC then
		local v = {
			fullName = handle:GetFullName(),
			fieldName = "MeshId",
			editableMesh = renderMeshesDataHandle.editable,
			scale = scale,
			context = rootInstance.Name,
		}

		local v2 = {
			isServer = isBackend,
			shouldYield = false,
		}

		local meshMinMax, _, v3, v4 = getMeshMinMax(v, v2)
		if not meshMinMax then
			call:fetchError(string.format("Failed to compute mesh min/max for %s", handle:GetFullName()))
		end

		if v3 and v4 then
			local midpoint = (v3 + v4) / 2
			local maxDistance = getFIntUGCValidateMeshCenteringHundredsThreshold() / 100
			if midpoint.Magnitude > maxDistance then
				call:fail(ErrorSourceStrings.Keys.MeshGeometry_NotCentered, {
					meshName = handle:GetFullName(),
					fieldName = "MeshId",
				})
			end
		end
	end
end

return MeshBoundsValid