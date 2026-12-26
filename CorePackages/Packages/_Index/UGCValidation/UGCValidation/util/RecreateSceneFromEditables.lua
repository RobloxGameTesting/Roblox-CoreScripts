local Package = script.Parent.Parent
local Types = require(Package.util.Types)
local AssetService = game:GetService("AssetService")
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local R15plusUtils = require(Package.util.R15plusUtils)
local RigBuilder = require(Package.util.RigBuilder)
local buildEmoteKeyframeSequenceFromCurveAnim = require(Package.util.buildEmoteKeyframeSequenceFromCurveAnim)

local getEngineFeatureEngineUGCValidateEmoteAnimationExport = require(Package.flags.getEngineFeatureEngineUGCValidateEmoteAnimationExport)

local RecreateSceneFromEditables = {}

RecreateSceneFromEditables.requiredData = {
	ValidationEnums.SharedDataMember.renderMeshesData,
	ValidationEnums.SharedDataMember.innerCagesData,
	ValidationEnums.SharedDataMember.outerCagesData,
	ValidationEnums.SharedDataMember.meshTextures,
}

local function createCagePart(meshPartAsync, p, p2, p3: string)
	local meshPartAsync2 = AssetService:CreateMeshPartAsync(Content.fromObject(p2.editable))
	meshPartAsync2.Name = `{meshPartAsync}_{p3}`
	meshPartAsync2.Size *= p.scale
	local cframe = CFrame.new(p2.origin.Position * p.scale) * p2.origin.Rotation
	meshPartAsync2.CFrame = meshPartAsync.CFrame * cframe
	return meshPartAsync2
end

local function copyMeshPart(part, p, meshTexture)
	local meshPartAsync = AssetService:CreateMeshPartAsync(Content.fromObject(p.editable))
	if meshTexture and not meshTexture.isPBR and meshTexture.Texture then
		meshPartAsync.TextureContent = Content.fromObject(meshTexture.Texture.editable)
	elseif meshTexture and meshTexture.isPBR then
		local surfaceAppearance = Instance.new("SurfaceAppearance")
		if meshTexture.ColorMap then
			surfaceAppearance.ColorMapContent = Content.fromObject(meshTexture.ColorMap.editable)
		end
		if meshTexture.MetalnessMap then
			surfaceAppearance.MetalnessMapContent = Content.fromObject(meshTexture.MetalnessMap.editable)
		end
		if meshTexture.NormalMap then
			surfaceAppearance.NormalMapContent = Content.fromObject(meshTexture.NormalMap.editable)
		end
		if meshTexture.RoughnessMap then
			surfaceAppearance.RoughnessMapContent = Content.fromObject(meshTexture.RoughnessMap.editable)
		end
		if meshTexture.EmissiveMask then
			surfaceAppearance.EmissiveMaskContent = Content.fromObject(meshTexture.EmissiveMask.editable)
		end

		surfaceAppearance.Parent = meshPartAsync
	end

	meshPartAsync.Name = part.Name
	meshPartAsync.Size = part.Size
	meshPartAsync.CFrame = part.CFrame

	for _, child in part:GetChildren() do
		if
			not child:IsA("Attachment") and not child:IsA("FaceControls")
			or R15plusUtils.checkFlagEnabledForAllowHrd() and child:IsA("Bone")
		then
			continue
		end

		local clone = child:Clone()
		clone.Parent = meshPartAsync
	end

	if R15plusUtils.checkFlagEnabledForAllowHrd() then
		local avatarBoneSchema = R15plusUtils.getAvatarBoneSchema(part.Name)
		local nameWhitelistOfClassInSchema = R15plusUtils.getNameWhitelistOfClassInSchema(
			avatarBoneSchema,
			"Attachment"
		)
		for childName, v in nameWhitelistOfClassInSchema do
			if not v or meshPartAsync:FindFirstChild(childName) ~= nil then
				continue
			end

			local attachment = part:FindFirstChild(childName, true)

			local cframe
			if attachment ~= nil then
				cframe = attachment.WorldCFrame
			else
				cframe = meshPartAsync.CFrame
			end

			local attachment2 = Instance.new("Attachment")
			attachment2.Name = childName
			attachment2.Parent = meshPartAsync
			attachment2.WorldCFrame = cframe
		end
	end

	return meshPartAsync
end

local function addBonesFromPoses(child, parent, defaultCharacter)
	for _, pose in child:GetChildren() do
		if pose:IsA("Pose") then
			local name = pose.Name
			local part = defaultCharacter:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				addBonesFromPoses(pose, part, defaultCharacter)
			else
				local bone = Instance.new("Bone")
				bone.Name = name
				bone.Parent = parent
				addBonesFromPoses(pose, bone, defaultCharacter)
			end
		end
	end
end

local function createEmoteExportScene(data)
	local defaultCharacter = RigBuilder.createDefaultCharacter(false)

	local emoteKeyframeSequenceFromCurveAnim
	if data.curveAnimations and #data.curveAnimations > 0 then
		emoteKeyframeSequenceFromCurveAnim = buildEmoteKeyframeSequenceFromCurveAnim(data.curveAnimations[1])
	end

	if not emoteKeyframeSequenceFromCurveAnim then
		error("Emote export requires a curve animation, but none was available")
	end

	emoteKeyframeSequenceFromCurveAnim.Parent = defaultCharacter

	local children = emoteKeyframeSequenceFromCurveAnim:GetChildren()
	local humanoidRootPart = defaultCharacter:FindFirstChild("HumanoidRootPart")
	if #children > 0 and humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		addBonesFromPoses(children[1], humanoidRootPart, defaultCharacter)
	end

	defaultCharacter:PivotTo(CFrame.new())
	return defaultCharacter
end

function RecreateSceneFromEditables.createModelForGltfExport(data)
	if
		getEngineFeatureEngineUGCValidateEmoteAnimationExport()
		and data.uploadCategory == ValidationEnums.UploadCategory.EMOTE_ANIMATION
	then
		return createEmoteExportScene(data)
	end

	local model = Instance.new("Model")
	local descendants = data.rootInstance:GetDescendants()
	table.insert(descendants, data.rootInstance)
	for _, part in descendants do
		if not part:IsA("MeshPart") then
			continue
		end

		local name = part.Name
		local entry = data.renderMeshesData[name]
		if not entry then
			error("Missing editable data")
		end

		local meshTexture = data.meshTextures[name]
		local meshPartAsync = copyMeshPart(part, entry, meshTexture)
		meshPartAsync.Parent = model

		local entry2 = data.outerCagesData[name]
		if entry2 then
			local cagePart = createCagePart(meshPartAsync, entry, entry2, "OuterCage")
			cagePart.Parent = model
		end

		local entry3 = data.innerCagesData[name]
		if entry3 then
			local cagePart = createCagePart(meshPartAsync, entry, entry3, "InnerCage")
			cagePart.Parent = model
		end

		if data.uploadCategory == ValidationEnums.UploadCategory.FULL_BODY then
			meshPartAsync.Name = `{name}_Geo`
		end
	end

	model:PivotTo(CFrame.new())
	return model
end

return RecreateSceneFromEditables