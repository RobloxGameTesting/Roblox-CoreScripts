local AvatarAnimationLoader = require(script.Parent.AvatarAnimationLoader)
local AvatarPreviewUtils = require(script.Parent.AvatarPreviewUtils)
local createUiStateStore = require(script.Parent.Parent.Parent.Stores.Creators.createUiStateStore)

local list = { "idle", "walk", "run", "jump", "fall", "climb", "swim" }

local function waitForTrackLength(p): boolean
	local sum = 0
	while p.Length <= 0 and sum < 5 do
		task.wait(0.1)
		sum += 0.1
	end
	return p.Length > 0
end

local v = { kind = "Pack", animation = "idle" }

local function pickAnimation(child)
	if not child then
		return nil
	end
	local foundAnimation
	local maxValue = -math.huge
	for _, animation in child:GetChildren() do
		if animation:IsA("Animation") then
			local weight = animation:FindFirstChild("Weight")
			local value = if weight and weight:IsA("NumberValue") then weight.Value else 1
			if value > 0 and value > maxValue then
				foundAnimation = animation
				maxValue = value
			end
		end
	end
	return foundAnimation
end

local function createPreviewAnimationPlayer(data)
	local loader = if data and data.loader then data.loader else AvatarAnimationLoader
	local fn = if data and data.delay
		then data.delay
		else function(duration, callback): thread
			return task.delay(duration, callback)
		end
	local fn2 = if data and data.cancel
		then data.cancel
		else function(thread)
			task.cancel(thread)
		end

	local fn3 = if data and data.waitForLoad then data.waitForLoad else waitForTrackLength

	local Warn = if data and data.warn then data.warn else warn

	local count = 0
	local instances = {}
	local result
	local set = {}

	local instances2 = {}

	local function warnOnce(key: string, p: string, err) -- 2 equivalent calls inferred from this helper
		if not set[key] then
			set[key] = true
			Warn(p, err)
		end
	end

	local function destroyTracks()
		for _, instance in instances do
			pcall(function()
				instance:Stop(0)
				instance:Destroy()
			end)
		end
		table.clear(instances)
	end

	local function destroyEmoteAnimations()
		for k, instance in instances2 do
			pcall(function()
				instance:Destroy()
			end)
			instances2[k] = nil
		end
	end

	local function supersede() -- 2 equivalent calls inferred from this helper
		count += 1
		if result then
			fn2(result)
			result = nil
		end
	end

	local function stop() -- 1 equivalent call inferred from this helper
		supersede() -- inferred equivalent call
		destroyTracks()
	end

	local function getAnimator(instance): Instance? -- 1 equivalent call inferred from this helper
		local humanoid = instance:FindFirstChildOfClass("Humanoid")
		return if humanoid then humanoid:FindFirstChildOfClass("Animator") else nil
	end

	local function stopPlayingTracks(object)
		for _, playingAnimationTrack in object:GetPlayingAnimationTracks() do
			playingAnimationTrack:Stop(0)
		end
	end

	local function playAnimation(animator, animation): AnimationTrack
		local track = animator:LoadAnimation(animation)
		table.insert(instances, track)
		track.Looped = true
		track:Play(0.1)
		return track
	end

	local function retireOtherTracks(animator, result)
		for i = #instances, 1, -1 do
			local instance = instances[i]
			if instance ~= result then
				pcall(function()
					instance:Stop(0)
					instance:Destroy()
				end)
				table.remove(instances, i)
			end
		end
		pcall(function()
			for _, playingAnimationTrack in animator:GetPlayingAnimationTracks() do
				if playingAnimationTrack ~= result then
					playingAnimationTrack:Stop(0)
				end
			end
		end)
	end

	local function fallBackToIdle(instance, p) -- 7 equivalent calls inferred from this helper
		warnOnce("animation", "AvatarPreview could not play the animation, playing idle instead:", p) -- inferred equivalent call
		destroyTracks()
		local success, result = pcall(AvatarPreviewUtils.playIdleAnimation, instance)
		if success then
			if result then
				table.insert(instances, result)
			end
		else
			warnOnce("idle", "AvatarPreview could not play the idle animation:", result) -- inferred equivalent call
		end
	end

	local function playPack(instance, animator, animation: string, p: number)
		local animate = instance:FindFirstChild("Animate")
		local animations = {}
		local childNames = if animation == "all" then list else { animation }
		for _, childName in childNames do
			local animation2 = pickAnimation(if animate then animate:FindFirstChild(childName) else nil)
			if animation2 then
				table.insert(animations, animation2)
			end
		end
		if #animations == 0 then
			fallBackToIdle(instance, `the avatar has no {animation} animation`) -- inferred equivalent call
		else
			local v = 0
			local function playNext()
				if p ~= count then
					return
				end
				result = nil
				destroyTracks()
				v = v % #animations + 1
				local success, result2 = pcall(playAnimation, animator, animations[v])
				if success then
					task.spawn(function()
						local result3 = fn3(result2)
						if p ~= count then
							return
						end
						if not result3 then
							fallBackToIdle(instance, `the {animation} animation did not load`) -- inferred equivalent call
						elseif #animations > 1 then
							result = fn(math.max(result2.Length, 2), playNext)
						end
					end)
				else
					fallBackToIdle(instance, result2) -- inferred equivalent call
				end
			end
			playNext()
		end
	end

	local function playEmote(instance, animator, assetId: number, p: number) -- 1 equivalent call inferred from this helper
		task.spawn(function()
			local success, v = true, instances2[assetId]
			if not v then
				success, v = pcall(loader.loadEmoteAnimation, assetId)
			end

			if success and v then
				instances2[assetId] = v
			end
			if p ~= count then
				return
			end
			if not success or not v then
				fallBackToIdle(instance, if success then `emote {assetId} has no animation` else v) -- inferred equivalent call
				return
			end

			local success2, result = pcall(playAnimation, animator, v)
			if not success2 then
				fallBackToIdle(instance, result) -- inferred equivalent call
				return
			end
			local result2 = fn3(result)
			if p ~= count then
				pcall(function()
					result:Stop(0)
					result:Destroy()
				end)
				local index = table.find(instances, result)
				if index then
					table.remove(instances, index)
				end
				return
			end
			if result2 then
				retireOtherTracks(animator, result)
			else
				fallBackToIdle(instance, `emote {assetId} did not load`) -- inferred equivalent call
			end
		end)
	end

	return {
		play = function(instance, p)
			supersede() -- inferred equivalent call
			local animator = getAnimator(instance) -- inferred equivalent call
			if not animator then
				destroyTracks()
				return
			end
			local v2 = count
			local v3 = p or v
			if v3.kind ~= "Emote" then
				destroyTracks()
				pcall(stopPlayingTracks, animator)
			end
			if v3.kind == "Emote" then
				local humanoid = instance:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.RigType == Enum.HumanoidRigType.R6 then
					fallBackToIdle(instance, "emotes do not play on R6 avatars") -- inferred equivalent call
				else
					playEmote(instance, animator, v3.assetId, v2) -- inferred equivalent call
				end
			else
				playPack(instance, animator, v3.animation, v2)
			end
		end,
		stop = stop,
		destroy = function()
			stop() -- inferred equivalent call
			destroyEmoteAnimations()
		end,
	}
end

return createPreviewAnimationPlayer