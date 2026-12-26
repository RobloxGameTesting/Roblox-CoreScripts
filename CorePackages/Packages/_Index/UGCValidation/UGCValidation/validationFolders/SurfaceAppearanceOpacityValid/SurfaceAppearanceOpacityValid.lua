local Package = script.Parent.Parent.Parent

local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)
local FetchAllDesiredData = require(Package.validationSystem.dataFetchModules.FetchAllDesiredData)

local v = {
	ColorMap = true,
	NormalMap = true,
}

local SurfaceAppearanceOpacityValid = {}

SurfaceAppearanceOpacityValid.categories = { ValidationEnums.UploadCategory.RIGID_ACCESSORY }

SurfaceAppearanceOpacityValid.requiredData = {}
SurfaceAppearanceOpacityValid.conditionalData = { ValidationEnums.SharedDataMember.meshTextures }

SurfaceAppearanceOpacityValid.expectedFailures = {}

local function getIsOpaque(editable): boolean
	local pixelsBuffer = editable:ReadPixelsBuffer(Vector2.new(0, 0), editable.Size)
	for i = 0, buffer.len(pixelsBuffer) - 1, 4 do
		local byte = buffer.readu8(pixelsBuffer, i + 3)
		if byte < 255 then
			return false
		end
	end
	return true
end

function SurfaceAppearanceOpacityValid.run(call, p)
	local rootInstance = p.rootInstance
	local meshTextures = p.meshTextures

	if not meshTextures or meshTextures == FetchAllDesiredData.DATA_FETCH_FAILURE then
		call:fetchError("Failed to load texture data for surface appearance opacity check")
		return
	end

	local descendants = rootInstance:GetDescendants()
	table.insert(descendants, rootInstance)

	for _, part in descendants do
		if not part:IsA("MeshPart") then
			continue
		end

		local surfaceAppearance = part:FindFirstChildWhichIsA("SurfaceAppearance")
		if not surfaceAppearance then
			continue
		end

		if surfaceAppearance.AlphaMode ~= Enum.AlphaMode.Overlay then
			call:fail(
				ErrorSourceStrings.Keys.SAOpacity_InvalidAlphaMode,
				{ FullName = part:GetFullName() },
				surfaceAppearance
			)
		end

		local meshTexture = meshTextures[part.Name]
		if not meshTexture or not meshTexture.isPBR then
			continue
		end

		for fieldName, _ in v do
			local entry = meshTexture[fieldName]
			if not entry then
				continue
			end

			if entry.editable then
				local isOpaque = getIsOpaque(entry.editable)
				if not isOpaque then
					call:fail(ErrorSourceStrings.Keys.SAOpacity_TextureNotOpaque, {
						FullName = surfaceAppearance:GetFullName() .. "." .. fieldName,
					}, surfaceAppearance)
				end
			else
				call:fail(ErrorSourceStrings.Keys.SAOpacity_FailedToLoadTexture, {
					FullName = surfaceAppearance:GetFullName(),
					FieldName = fieldName,
				}, surfaceAppearance)
			end
		end
	end
end

return SurfaceAppearanceOpacityValid