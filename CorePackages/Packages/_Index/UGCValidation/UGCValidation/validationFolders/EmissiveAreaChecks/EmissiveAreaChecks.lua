local Package = script.Parent.Parent.Parent

local AssetService = game:GetService("AssetService")

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateEmissiveAreaChecks = require(Package.flags.getFFlagUGCValidateEmissiveAreaChecks)
local getFIntUGCValidateMaxEmissivePercentageBody = require(Package.flags.getFIntUGCValidateMaxEmissivePercentageBody)

local getFIntUGCValidateMaxEmissivePercentageDynamicHead = require(Package.flags.getFIntUGCValidateMaxEmissivePercentageDynamicHead)

local getFIntUGCValidateMaxEmissiveAreaRigidAccessory = require(Package.flags.getFIntUGCValidateMaxEmissiveAreaRigidAccessory)

local getFIntUGCValidateMaxEmissiveAreaLayeredClothing = require(Package.flags.getFIntUGCValidateMaxEmissiveAreaLayeredClothing)

local getFIntUGCValidateEmissiveR15BlockyBoundingBoxVolume = require(Package.flags.getFIntUGCValidateEmissiveR15BlockyBoundingBoxVolume)

local getFIntUGCValidationMaxEmissiveStrengthForAreaChecks = require(Package.flags.getFIntUGCValidationMaxEmissiveStrengthForAreaChecks)
local getFFlagUGCValidateEmissiveFixAreaChecks = require(Package.flags.getFFlagUGCValidateEmissiveFixAreaChecks)

local getFFlagUGCValidateEmissiveAreaChecksFixedAlgo = require(Package.flags.getFFlagUGCValidateEmissiveAreaChecksFixedAlgo)

local EmissiveAreaChecks = {}

EmissiveAreaChecks.fflag = getFFlagUGCValidateEmissiveAreaChecks
EmissiveAreaChecks.categories = {
	ValidationEnums.UploadCategory.TORSO_AND_LIMBS,
	ValidationEnums.UploadCategory.DYNAMIC_HEAD,
	ValidationEnums.UploadCategory.LAYERED_CLOTHING,
	ValidationEnums.UploadCategory.EYEBROW_EYELASH,
	ValidationEnums.UploadCategory.RIGID_ACCESSORY,
}
EmissiveAreaChecks.requiredData = {
	ValidationEnums.SharedDataMember.renderMeshesData,
	ValidationEnums.SharedDataMember.innerCagesData,
	ValidationEnums.SharedDataMember.meshTextures,
	ValidationEnums.SharedDataMember.rootInstance,
	ValidationEnums.SharedDataMember.uploadCategory,
}
EmissiveAreaChecks.expectedFailures = {}

local function getEmissiveStrength(data, childName: string) -- 3 equivalent calls inferred from this helper
	local rootInstance = data.rootInstance
	if rootInstance.Name ~= childName then
		rootInstance = data.rootInstance:FindFirstChild(childName, true)
	end
	if not rootInstance then
		return 0
	end
	local surfaceAppearance = rootInstance:FindFirstChildWhichIsA("SurfaceAppearance", true)
	return if surfaceAppearance then surfaceAppearance.EmissiveStrength else 0
end

local function getWeightedAreaForTextures(p, editable, editable2)
	local editable3 = p.editable
	local size = editable.Size
	local pixelsBuffer = editable:ReadPixelsBuffer(Vector2.zero, size)
	local editablePixelsBuffer

	if editable2 then
		editablePixelsBuffer = editable2:ReadPixelsBuffer(Vector2.zero, editable2.Size)
	end
	local sum = 0
	local sum2 = 0

	for _, face in editable3:GetFaces() do
		local faceVertices = editable3:GetFaceVertices(face)
		local position = editable3:GetPosition(faceVertices[1])
		local vector = (editable3:GetPosition(faceVertices[2]) - position) * p.scale
		local product = (editable3:GetPosition(faceVertices[3]) - position) * p.scale
		local halfMagnitude = vector:Cross(product).Magnitude * 0.5
		if halfMagnitude == 0 then
			continue
		end

		sum2 += halfMagnitude

		local faceUVs = editable3:GetFaceUVs(face)
		local uv = editable3:GetUV(faceUVs[1])
		local editableUv = editable3:GetUV(faceUVs[2])
		local uv2 = editable3:GetUV(faceUVs[3])
		if not uv or not editableUv or not uv2 then
			continue
		end
		local vector_2 = (uv + editableUv + uv2) / 3
		local rounded = math.floor(vector_2.X % 1 * size.X)
		local rounded2 = math.floor(vector_2.Y % 1 * size.Y)
		local offset = (rounded2 * size.X + rounded) * 4
		local byte = buffer.readu8(pixelsBuffer, offset)

		local v = 1
		if editable2 then
			local editableSize = editable2.Size
			local rounded3 = math.floor(vector_2.X % 1 * editableSize.X)
			local rounded4 = math.floor(vector_2.Y % 1 * editableSize.Y)
			local offset2 = (rounded4 * editableSize.X + rounded3) * 4
			local byte2 = buffer.readu8(editablePixelsBuffer, offset2)
			local byte3 = buffer.readu8(editablePixelsBuffer, offset2 + 1)
			local byte4 = buffer.readu8(editablePixelsBuffer, offset2 + 2)
			v = (byte2 + byte3 + byte4) / 765
		end

		sum += halfMagnitude * byte * v
	end

	return sum / 255, sum2
end

local function getTotalEmissiveSurfaceArea(p, editable)
	local editable2 = p.editable
	local size = editable.Size
	local pixelsBuffer = editable:ReadPixelsBuffer(Vector2.zero, size)
	local sum = 0
	local sum2 = 0

	for _, face in editable2:GetFaces() do
		local faceVertices = editable2:GetFaceVertices(face)
		local position = editable2:GetPosition(faceVertices[1])
		local vector = (editable2:GetPosition(faceVertices[2]) - position) * p.scale
		local product = (editable2:GetPosition(faceVertices[3]) - position) * p.scale
		local halfMagnitude = vector:Cross(product).Magnitude * 0.5
		if halfMagnitude == 0 then
			continue
		end

		local faceUVs = editable2:GetFaceUVs(face)
		local uv = editable2:GetUV(faceUVs[1])
		local editableUv = editable2:GetUV(faceUVs[2])
		local uv2 = editable2:GetUV(faceUVs[3])
		if not uv or not editableUv or not uv2 then
			continue
		end
		local vector_2 = (uv + editableUv + uv2) / 3
		local rounded = math.floor(vector_2.X % 1 * size.X)
		local rounded2 = math.floor(vector_2.Y % 1 * size.Y)
		local offset = (rounded2 * size.X + rounded) * 4
		local byte = buffer.readu8(pixelsBuffer, offset)

		sum += halfMagnitude
		sum2 += halfMagnitude * byte
	end

	return sum2 / 255, sum
end

local function getEmissiveFraction(p, editable, data, meshName: string) -- 1 equivalent call inferred from this helper
	local totalEmissiveSurfaceArea, sum = getTotalEmissiveSurfaceArea(p, editable)
	if sum > 0 then
		return totalEmissiveSurfaceArea
			/ sum
			* getEmissiveStrength(data, meshName) -- inferred equivalent call
			/ getFIntUGCValidationMaxEmissiveStrengthForAreaChecks()
	end
	return 0
end

local function getTotalEmissiveArea(p, emissiveMask, data, meshName: string) -- 1 equivalent call inferred from this helper
	local editable = emissiveMask.editable
	local meshTexture = data.meshTextures[meshName]
	local colorMap = meshTexture.ColorMap
	local colorMapEditable
	if colorMap then
		colorMapEditable = colorMap.editable
	end
	return getWeightedAreaForTextures(p, editable, colorMapEditable)
end

local function runEmissiveAreaChecks(call, data)
	for meshName, v in data.renderMeshesData do
		local meshTexture = data.meshTextures[meshName]
		local emissiveMask = if meshTexture then meshTexture.EmissiveMask else nil
		if not emissiveMask then
			continue
		end

		local name = data.uploadEnum.assetType.Name
		local v2, v3 = getTotalEmissiveArea(v, emissiveMask, data, meshName) -- inferred equivalent call
		local emissiveStrength = meshTexture.EmissiveStrength
		local emissiveTint = meshTexture.EmissiveTint
		local v4 = (emissiveTint.R + emissiveTint.G + emissiveTint.B) / 3
		local ratio = emissiveStrength / getFIntUGCValidationMaxEmissiveStrengthForAreaChecks()
		v2 = v2 * v4 * ratio

		if data.uploadCategory == ValidationEnums.UploadCategory.RIGID_ACCESSORY then
			if v2 > getFIntUGCValidateMaxEmissiveAreaRigidAccessory() then
				call:fail(ErrorSourceStrings.Keys.EmissiveArea_SurfaceAreaExceededNew, {
					assetTypeName = name,
					emissiveArea = string.format("%.2f", v2),
					maxEmissiveArea = tostring(getFIntUGCValidateMaxEmissiveAreaRigidAccessory()),
				})
			end
		elseif
			data.uploadCategory == ValidationEnums.UploadCategory.TORSO_AND_LIMBS
			or data.uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD
		then
			local ratio2 = v2 / v3
			local maxEmissivePercentage = getFIntUGCValidateMaxEmissivePercentageBody()
			if data.uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD then
				maxEmissivePercentage = getFIntUGCValidateMaxEmissivePercentageDynamicHead()
			end
			if ratio2 > maxEmissivePercentage / 100 then
				call:fail(ErrorSourceStrings.Keys.EmissiveArea_AboveThresholdNew, {
					meshName = meshName,
					emissivePercentage = string.format("%.2f", ratio2 * 100),
					maxEmissivePercentage = tostring(maxEmissivePercentage),
				})
			end
		else
			local entry = data.innerCagesData[meshName]
			local model = Instance.new("Model")
			local meshPartAsync = AssetService:CreateMeshPartAsync(Content.fromObject(entry.editable))
			meshPartAsync.Parent = model
			local _, size = model:GetBoundingBox()
			local product = size.X * size.Y * size.Z
			local fIntUGCValidateEmissiveR15BlockyBoundingBoxVolume = getFIntUGCValidateEmissiveR15BlockyBoundingBoxVolume()
			local v5 = (fIntUGCValidateEmissiveR15BlockyBoundingBoxVolume / product) ^ (2 / 3)
			v2 *= v5

			if v2 > getFIntUGCValidateMaxEmissiveAreaLayeredClothing() then
				call:fail(ErrorSourceStrings.Keys.EmissiveArea_SurfaceAreaExceededNew, {
					assetTypeName = name,
					emissiveArea = string.format("%.2f", v2),
					maxEmissiveArea = tostring(getFIntUGCValidateMaxEmissiveAreaLayeredClothing()),
				})
			end
		end
	end
end

function EmissiveAreaChecks.run(call, data)
	if getFFlagUGCValidateEmissiveAreaChecksFixedAlgo() then
		runEmissiveAreaChecks(call, data)
		return
	end
	for meshName, v in data.renderMeshesData do
		local meshTexture = data.meshTextures[meshName]
		local emissiveMask = if meshTexture then meshTexture.EmissiveMask else nil
		if not emissiveMask then
			continue
		end

		if data.uploadCategory == ValidationEnums.UploadCategory.RIGID_ACCESSORY then
			local totalEmissiveSurfaceArea = getTotalEmissiveSurfaceArea(v, emissiveMask.editable)
			if getFFlagUGCValidateEmissiveFixAreaChecks() then
				totalEmissiveSurfaceArea = totalEmissiveSurfaceArea
					* getEmissiveStrength(data, meshName) -- inferred equivalent call
					/ getFIntUGCValidationMaxEmissiveStrengthForAreaChecks()
			end
			if totalEmissiveSurfaceArea > getFIntUGCValidateMaxEmissiveAreaRigidAccessory() then
				call:fail(ErrorSourceStrings.Keys.EmissiveArea_SurfaceAreaExceeded, {
					meshName = meshName,
					emissiveArea = string.format("%.2f", totalEmissiveSurfaceArea),
					maxEmissiveArea = tostring(getFIntUGCValidateMaxEmissiveAreaRigidAccessory()),
				})
			end
		elseif
			data.uploadCategory == ValidationEnums.UploadCategory.TORSO_AND_LIMBS
			or data.uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD
		then
			local emissiveFraction = getEmissiveFraction(v, emissiveMask.editable, data, meshName) -- inferred equivalent call
			local maxEmissivePercentage = getFIntUGCValidateMaxEmissivePercentageBody()
			if data.uploadCategory == ValidationEnums.UploadCategory.DYNAMIC_HEAD then
				maxEmissivePercentage = getFIntUGCValidateMaxEmissivePercentageDynamicHead()
			end
			if emissiveFraction > maxEmissivePercentage / 100 then
				call:fail(ErrorSourceStrings.Keys.EmissiveArea_AboveThreshold, {
					meshName = meshName,
					emissivePercentage = string.format("%.2f", emissiveFraction * 100),
					maxEmissivePercentage = tostring(maxEmissivePercentage),
				})
			end
		else
			local entry = data.innerCagesData[meshName]
			local model = Instance.new("Model")
			local meshPartAsync = AssetService:CreateMeshPartAsync(Content.fromObject(entry.editable))
			meshPartAsync.Parent = model
			local _, size = model:GetBoundingBox()
			local product = size.X * size.Y * size.Z
			local fIntUGCValidateEmissiveR15BlockyBoundingBoxVolume = getFIntUGCValidateEmissiveR15BlockyBoundingBoxVolume()
			local v2 = ((fIntUGCValidateEmissiveR15BlockyBoundingBoxVolume / product) ^ (1 / 3)) ^ 2
			local totalEmissiveSurfaceArea = getTotalEmissiveSurfaceArea(v, emissiveMask.editable)
			if getFFlagUGCValidateEmissiveFixAreaChecks() then
				totalEmissiveSurfaceArea = totalEmissiveSurfaceArea
					* getEmissiveStrength(data, meshName) -- inferred equivalent call
					/ getFIntUGCValidationMaxEmissiveStrengthForAreaChecks()
			end
			totalEmissiveSurfaceArea *= v2

			if totalEmissiveSurfaceArea > getFIntUGCValidateMaxEmissiveAreaLayeredClothing() then
				call:fail(ErrorSourceStrings.Keys.EmissiveArea_SurfaceAreaExceeded, {
					meshName = meshName,
					emissiveArea = string.format("%.2f", totalEmissiveSurfaceArea),
					maxEmissiveArea = tostring(getFIntUGCValidateMaxEmissiveAreaLayeredClothing()),
				})
			end
		end
	end
end

return EmissiveAreaChecks