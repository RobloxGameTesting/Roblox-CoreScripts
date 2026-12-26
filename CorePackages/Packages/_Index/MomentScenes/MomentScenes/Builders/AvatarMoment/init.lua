local Types = require(script.Parent.Parent.Types)
local avatarFloorPosition = require(script.Parent._Utils.avatarFloorPosition)
local frameCamera = require(script.Parent._Utils.frameCamera)
local cameraPath = require(script.Parent._Utils.cameraPath)
local avatarBackground = require(script.Parent._Utils.avatarBackground)
local avatarRig = require(script.Parent._Utils.avatarRig)
local applyDefaultClothing = require(script.Parent._Utils.applyDefaultClothing)
local createPlayhead = require(script.Parent._Utils.createPlayhead)
local addKeyLight = require(script.addKeyLight)
local addFallbackBackdrop = require(script.addFallbackBackdrop)
local resolveOutfit = require(script.resolveOutfit)
local emotes = require(script.emotes)
local Flags = require(script.Flags)

local function resolveBackgroundAssetId(backgroundAssetId: number?) -- 1 equivalent call inferred from this helper
	if typeof(backgroundAssetId) == "number" and backgroundAssetId > 0 then
		return backgroundAssetId
	end
	return avatarBackground.DEFAULT_ASSET_ID
end

local function resolveEmoteId(options, rigType)
	if emotes.isName(options.emote) then
		return emotes.resolve(options.emote, rigType)
	end
	if options.emote ~= nil then
		warn(`AvatarMoment: unknown emote {options.emote}, falling through to emoteId or wave`)
	end
	if typeof(options.emoteId) == "number" and options.emoteId > 0 then
		if rigType == Enum.HumanoidRigType.R6 then
			warn(
				`AvatarMoment: emoteId {options.emoteId} plays as authored on an R6 rig, and an R15 clip will not move it. The emote arg resolves per rig.`
			)
		end
		return options.emoteId
	end
	return emotes.resolve("wave", rigType)
end

local function addBackdrop(live3DScene, backgroundAssetId: number?) -- 1 equivalent call inferred from this helper
	addKeyLight(live3DScene)
	local backgroundAssetId2 = resolveBackgroundAssetId(backgroundAssetId) -- inferred equivalent call
	local backdrop = avatarBackground.attach(live3DScene, backgroundAssetId2)
	if backdrop == nil then
		addFallbackBackdrop(live3DScene)
	end
	return backdrop
end

local function positiveId(id) -- 2 equivalent calls inferred from this helper
	if typeof(id) == "number" and id > 0 then
		return id
	end
	return nil
end

local function resolveSnapshot(options)
	local positiveId2 = positiveId(options.outfitId) -- inferred equivalent call
	local positiveId3 = positiveId(options.userId) -- inferred equivalent call
	if positiveId2 ~= nil and positiveId3 ~= nil then
		error("AvatarMoment: supply outfitId or userId, not both")
	end
	if positiveId2 ~= nil then
		return resolveOutfit.resolve(positiveId2)
	end
	if positiveId3 ~= nil then
		return resolveOutfit.resolveUser(positiveId3)
	end
	error("AvatarMoment: outfitId or userId (positive number) is required")
end

local function buildAvatarMoment(options)
	local options2 = options or {}

	local v

	if Flags.MomentScenesAvatarMomentUserId then
		v = resolveSnapshot(options2)
	else
		if typeof(options2.outfitId) ~= "number" or options2.outfitId <= 0 then
			error("AvatarMoment: outfitId (positive number) is required")
		end
		v = resolveOutfit.resolve(options2.outfitId)
	end

	local live3DScene = Instance.new("Model")
	live3DScene.Name = "Live3DScene"

	local backdrop = addBackdrop(live3DScene, options2.backgroundAssetId) -- inferred equivalent call

	live3DScene.WorldPivot = CFrame.new()
	if backdrop ~= nil then
		avatarBackground.pinToParent(backdrop, live3DScene)
	end

	local humanoidDescription = v.humanoidDescription
	if Flags.MomentScenesAvatarMomentDefaultClothing then
		humanoidDescription = applyDefaultClothing(humanoidDescription)
	end
	local avatar = avatarRig.createAvatar(humanoidDescription, v.rigType)
	avatar.Name = "Avatar"
	local humanoid = avatar:FindFirstChildOfClass("Humanoid")
	if humanoid ~= nil then
		humanoid.NameOcclusion = Enum.NameOcclusion.OccludeAll
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.NameDisplayDistance = 0
	end
	avatarFloorPosition.positionOnFloor(avatar, 0, CFrame.new())
	avatar.Parent = live3DScene

	local v2
	if v.gearAssetId ~= nil then
		v2 = avatarRig.equipGear(avatar, v.gearAssetId, v.rigType)
	end

	local sceneCamera = Instance.new("Camera")
	sceneCamera.Name = "SceneCamera"
	sceneCamera.CameraType = Enum.CameraType.Scriptable
	sceneCamera.FieldOfView = 56
	sceneCamera.Parent = live3DScene

	local cameraPath2 = options2.cameraPath or "subtle"
	local resolved = cameraPath.resolve(cameraPath2)

	local fn
	if cameraPath.framingFor(cameraPath2) == "face" then
		fn = frameCamera.fitStandingFace
	else
		fn = frameCamera.fitStandingCharacters
	end
	local _, position, v3 = fn({ avatar }, sceneCamera.FieldOfView)
	sceneCamera.Focus = CFrame.new(position)

	local emoteId = resolveEmoteId(options2, v.rigType)
	local result = avatarRig.playEmote(avatar, emoteId)
	local tracks = if result ~= nil then { result } else {}

	local function duration() -- 2 equivalent calls inferred from this helper
		local length = if result ~= nil then result.Length else 0
		if length <= 0 then
			return 0
		end
		return length * 4
	end

	local playhead = createPlayhead({
		root = live3DScene,
		tracks = tracks,
		animator = if humanoid ~= nil then humanoid:FindFirstChildOfClass("Animator") else nil,
		getDuration = duration,
		syncVisuals = function(x: number)
			local duration2 = duration() -- inferred equivalent call
			local v = if duration2 > 0 then x % duration2 / duration2 else 0
			sceneCamera.CFrame = cameraPath.eval(position, v3, resolved, v)
		end,
		play = function(callback)
			if humanoid ~= nil then
				humanoid.AutoRotate = false
			end
			callback()
		end,
		dispose = function(callback)
			if v2 ~= nil then
				v2:Stop(0)
				v2 = nil
			end
			callback()
		end,
	})

	local flag = duration() > 0 -- inferred equivalent call

	return {
		root = live3DScene,
		camera = sceneCamera,
		playhead = playhead,
		capabilities = {
			canUserToggle = flag,
			hasDuration = flag,
		},
		dispose = playhead.dispose,
	}
end

return buildAvatarMoment