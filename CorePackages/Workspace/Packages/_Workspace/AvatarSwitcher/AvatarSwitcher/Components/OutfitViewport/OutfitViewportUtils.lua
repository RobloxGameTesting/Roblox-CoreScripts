local Players = game:GetService("Players")
local AvatarEditorService = game:GetService("AvatarEditorService")

local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local OutfitViewportUtils = {}

local text = game:DefineFastString("AvatarSwitcherEmoteIds", "3344650532,3344585679,5911729486")

local FFlagAvatarSwitcherAccurateAvatarWarning = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherAccurateAvatarWarning
local defineFastFlag = game:DefineFastFlag("AvatarSwitcherMakeupSupport", false)

function OutfitViewportUtils.buildOutfitModel(p: number, p2)
	local humanoidDescription = Players:GetHumanoidDescriptionFromOutfitIdAsync(p)
	local conformToAvatarRulesAsync = AvatarEditorService:ConformToAvatarRulesAsync(humanoidDescription)
	local humanoidModelFromDescriptionAsync = Players:CreateHumanoidModelFromDescriptionAsync(
		conformToAvatarRulesAsync,
		p2
	)
	if FFlagAvatarSwitcherAccurateAvatarWarning then
		return humanoidModelFromDescriptionAsync, conformToAvatarRulesAsync
	end
	return humanoidModelFromDescriptionAsync
end

function OutfitViewportUtils.getCameraDistance(instance, p: number)
	local _, size = instance:GetBoundingBox()
	return (size / 2).Magnitude / math.sin(math.rad(p / 2))
end

function OutfitViewportUtils.loadIdleAnimationForAvatar(instance): AnimationTrack?
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end

	local animate = instance:FindFirstChild("Animate")
	if not animate then
		return nil
	end

	local idle = animate:FindFirstChild("idle")
	if not idle then
		return nil
	end

	local animation = idle:FindFirstChildOfClass("Animation")
	if not animation then
		return nil
	end

	local track = animator:LoadAnimation(animation)
	track.Looped = true
	return track
end

function OutfitViewportUtils.loadAnimationTrackForAvatar(p: string, instance): AnimationTrack?
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = "rbxassetid://" .. p
	local track = animator:LoadAnimation(animation)
	return track
end

local lastValue
function OutfitViewportUtils.playRandomEmote(instance)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local isR15 = humanoid and humanoid.RigType == Enum.HumanoidRigType.R15
	local animationTrackForAvatar

	local success, result = pcall(function()
		return string.split(text)
	end)

	if isR15 and success and #result > 0 then
		local entry
		repeat
			entry = result[math.random(#result)]
		until entry ~= lastValue or #result == 1

		animationTrackForAvatar = OutfitViewportUtils.loadAnimationTrackForAvatar(entry, instance)
		lastValue = entry
	end

	task.spawn(function()
		if animationTrackForAvatar then
			animationTrackForAvatar.Looped = false
			animationTrackForAvatar:Play()
			animationTrackForAvatar.Stopped:Wait()
		end

		if instance.Parent == nil then
			return
		end

		local idleAnimationForAvatar = OutfitViewportUtils.loadIdleAnimationForAvatar(instance)
		if idleAnimationForAvatar then
			idleAnimationForAvatar.Looped = true
			idleAnimationForAvatar:Play()
		end
	end)
end

function OutfitViewportUtils.hasMissingAccessoriesInHumanoid(a, b): boolean
	local accessories = b:GetAccessories(true)
	local accessories2 = a:GetAccessories()

	return #accessories > #accessories2
end

local function getAssetIdsInHumanoidDescription(instance)
	local assetIdsInHumanoidDescription = {}

	for _, accessory in instance:GetAccessories(true) do
		assetIdsInHumanoidDescription[accessory.AssetId] = true
	end

	assetIdsInHumanoidDescription[instance.Face] = true
	assetIdsInHumanoidDescription[instance.Head] = true
	assetIdsInHumanoidDescription[instance.Torso] = true
	assetIdsInHumanoidDescription[instance.LeftArm] = true
	assetIdsInHumanoidDescription[instance.RightArm] = true
	assetIdsInHumanoidDescription[instance.LeftLeg] = true
	assetIdsInHumanoidDescription[instance.RightLeg] = true

	assetIdsInHumanoidDescription[instance.GraphicTShirt] = true
	assetIdsInHumanoidDescription[instance.Pants] = true
	assetIdsInHumanoidDescription[instance.Shirt] = true

	assetIdsInHumanoidDescription[instance.ClimbAnimation] = true
	assetIdsInHumanoidDescription[instance.FallAnimation] = true
	assetIdsInHumanoidDescription[instance.IdleAnimation] = true
	assetIdsInHumanoidDescription[instance.JumpAnimation] = true
	assetIdsInHumanoidDescription[instance.MoodAnimation] = true
	assetIdsInHumanoidDescription[instance.RunAnimation] = true
	assetIdsInHumanoidDescription[instance.SwimAnimation] = true
	assetIdsInHumanoidDescription[instance.WalkAnimation] = true

	if defineFastFlag then
		for _, makeupDescription in instance:GetChildren() do
			if makeupDescription:IsA("MakeupDescription") then
				assetIdsInHumanoidDescription[makeupDescription.AssetId] = true
			end
		end
	end

	return assetIdsInHumanoidDescription
end

function OutfitViewportUtils.hasMissingAssetsInDescription(instance, items): boolean
	local assetIdsInHumanoidDescription = getAssetIdsInHumanoidDescription(instance)

	for _, item in items do
		if not assetIdsInHumanoidDescription[item] then
			return true
		end
	end

	return false
end

return OutfitViewportUtils