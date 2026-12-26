local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local AvatarStateTypes = require(AvatarWorkshop.Stores.AvatarStateTypes)

local AvatarPreviewUtils = {}

local function getLayeredClothingKey(instance): string
	local texts = {}

	for _, accessory in instance:GetAccessories(false) do
		table.insert(texts, `{accessory.AssetId}:{accessory.Order or 0}:{accessory.Puffiness or 1}`)
	end
	for _, makeupDescription in instance:GetChildren() do
		if makeupDescription:IsA("MakeupDescription") then
			table.insert(
				texts,
				`makeup:{makeupDescription.MakeupType.Name}:{makeupDescription.AssetId}:{makeupDescription.Order}`
			)
		end
	end
	table.sort(texts)
	return table.concat(texts, ",")
end

local function getBodyKey(data): string -- 2 equivalent calls inferred from this helper
	return `{data.Head},{data.Torso},{data.LeftArm},{data.RightArm},{data.LeftLeg},{data.RightLeg},`
		.. `{data.BodyTypeScale},{data.DepthScale},{data.HeadScale},{data.HeightScale},{data.ProportionScale},{data.WidthScale}`
end

function AvatarPreviewUtils.needsClusterComposition(p, p2): boolean
	if p.rigType ~= Enum.HumanoidRigType.R15 then
		return false
	end
	local humanoidDescription = p.humanoidDescription
	local layeredClothingKey = getLayeredClothingKey(humanoidDescription)
	if layeredClothingKey == "" then
		return false
	end
	return p2 == nil
		or getLayeredClothingKey(p2) ~= layeredClothingKey
		or getBodyKey(p2) ~= getBodyKey(humanoidDescription) -- inferred equivalent call
end

function AvatarPreviewUtils.disableChromeWindowDrag(instance): Instance?
	local screenGui = instance:FindFirstAncestorOfClass("ScreenGui")
	local inputWrapper = screenGui and screenGui:FindFirstChild("InputWrapper", true)
	if inputWrapper and inputWrapper:IsA("Frame") and inputWrapper.Interactable then
		inputWrapper.Interactable = false
		return inputWrapper
	end
	return nil
end

function AvatarPreviewUtils.playIdleAnimation(instance): AnimationTrack?
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end

	for _, playingAnimationTrack in animator:GetPlayingAnimationTracks() do
		playingAnimationTrack:Stop(0)
		if playingAnimationTrack.Name == "AvatarPreviewIdle" then
			playingAnimationTrack:Destroy()
		end
	end

	local animate = instance:FindFirstChild("Animate")
	local idle = animate and animate:FindFirstChild("idle")
	local animation = idle and idle:FindFirstChildOfClass("Animation")
	if not animation then
		return nil
	end

	local avatarPreviewIdle = animator:LoadAnimation(animation)
	avatarPreviewIdle.Name = "AvatarPreviewIdle"
	avatarPreviewIdle.Looped = true
	avatarPreviewIdle:Play()
	return avatarPreviewIdle
end

return AvatarPreviewUtils