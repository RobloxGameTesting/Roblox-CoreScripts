local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent

local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader

local FFlagProfilePlatformMeTabMobileProfileHero = require(parent.SharedFlags).FFlagProfilePlatformMeTabMobileProfileHero

local function getAnimator(instance): Instance? -- 2 equivalent calls inferred from this helper
	local humanoid = instance:FindFirstChild("Humanoid")
	local animator = humanoid and humanoid:FindFirstChild("Animator")
	return if animator and animator:IsA("Animator") then animator else nil
end

local AvatarScene = {}

function AvatarScene.place(model, p, p2: number?)
	local primaryPart = model.PrimaryPart
	if not primaryPart then
		return
	end
	primaryPart.CFrame = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -10))
	local rightFoot = model:FindFirstChild("RightFoot") or model:FindFirstChild("Right Leg")
	if not rightFoot or not rightFoot:IsA("BasePart") then
		return
	end
	local y = rightFoot.Position.Y - rightFoot.Size.Y / 2
	local y2 = primaryPart.Position.Y + (-3 - y)
	primaryPart.CFrame = CFrame.lookAt(Vector3.new(0, y2, 0), Vector3.new(0, 0, -10))

	if FFlagProfilePlatformNewProfileHeader and p then
		local cframe, size = model:GetBoundingBox()
		local y3 = size.Y + 2
		local v = FFlagProfilePlatformMeTabMobileProfileHero and p2 or 1
		local clamped = math.clamp(
			y3 / 1.4004150764194194 * v,
			6.5 * v,
			8 * v
		)

		p.CFrame = CFrame.lookAt(Vector3.new(0, 0, -clamped), Vector3.new(0, cframe.Position.Y, 10))
	end
end

function AvatarScene.playIdle(instance): AnimationTrack?
	local animate = instance:FindFirstChild("Animate")
	local idle = animate and animate:FindFirstChild("idle")
	local animation1 = idle and idle:FindFirstChild("Animation1")
	local animator = getAnimator(instance) -- inferred equivalent call
	if not animation1 or not animation1:IsA("Animation") or not animator then
		return nil
	end
	local track = animator:LoadAnimation(animation1)
	track:Play()
	return track
end

function AvatarScene.playEmote(instance, animation, object)
	local animator = getAnimator(instance) -- inferred equivalent call
	if not animator then
		return
	end
	local track = animator:LoadAnimation(animation)
	track.Looped = false
	if object then
		object:Stop(0.2)
		track.Stopped:Once(function()
			if instance.Parent ~= nil then
				object:Play(0.2)
			end
		end)
	end
	track:Play(0.2)
end

function AvatarScene.getEquippedEmoteAssetId(instance)
	local humanoid = instance:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end
	local success, result = pcall(function()
		return humanoid:GetAppliedDescription()
	end)
	if not success or not result then
		return nil
	end
	local equippedEmotes = result:GetEquippedEmotes()
	local foundEquippedEmote
	for _, equippedEmote in equippedEmotes do
		if foundEquippedEmote == nil or equippedEmote.Slot < foundEquippedEmote.Slot then
			foundEquippedEmote = equippedEmote
		end
	end
	if foundEquippedEmote == nil then
		return nil
	end
	local emote = result:GetEmotes()[foundEquippedEmote.Name]
	return if emote then emote[1] else nil
end

return AvatarScene