local EmoteHelper = {}

local CorePackages = game:GetService("CorePackages")

local result = require(CorePackages.Workspace.Packages.CoreScriptsInitializer).CoreLogger:new(script.Name)

local FFlagEmoteHelperInjectableWait = require(script.Parent.Flags.FFlagEmoteHelperInjectableWait)

EmoteHelper.EMOTE_LOOP_TRANSITION_WAIT_TIME = 0.3
EmoteHelper.EMOTE_LOOP_WAIT_TIMEOUT = 5

EmoteHelper.wait = if FFlagEmoteHelperInjectableWait then wait else nil

EmoteHelper.LegacyDefaultEmotes = {
	wave = true,
	point = true,
	dance = true,
	dance2 = true,
	dance3 = true,
	laugh = true,
	cheer = true,
}

local function clearConnection(connection) -- 2 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

function EmoteHelper.getAnyActiveDefaultChatTriggeredEmoteTrack(player)
	if not player.Character then
		return nil
	end

	local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		return nil
	end

	local playingAnimationTracks = animator:GetPlayingAnimationTracks()

	for _, animationTrack in pairs(playingAnimationTracks) do
		if animationTrack.Animation and animationTrack.Animation.Parent and animationTrack:IsA("AnimationTrack") then
			local name = animationTrack.Animation.Parent.Name
			if EmoteHelper.LegacyDefaultEmotes[name] and animationTrack.IsPlaying then
				return animationTrack
			end
		end
	end

	return nil
end

local function waitForEmoteEventInternal(player, anyActiveDefaultChatTriggeredEmoteTrack, timeout, callback)
	local bindableEvent = Instance.new("BindableEvent")

	local lastTime = os.clock()
	local running = true

	local function fn() -- 3 equivalent calls inferred from this helper
		if running and bindableEvent then
			running = false
			bindableEvent:Fire()
		end
	end

	local stoppedConnection = anyActiveDefaultChatTriggeredEmoteTrack.Stopped:Connect(function()
		result:trace("EmoteHelper.waitForEmoteEventInternal: Stopped")
		fn() -- inferred equivalent call
	end)

	local keyframeReachedConnection = anyActiveDefaultChatTriggeredEmoteTrack.KeyframeReached:Connect(function(keyframeName)
		if keyframeName == "End" and (not anyActiveDefaultChatTriggeredEmoteTrack.Looped or timeout) then
			result:trace("EmoteHelper.waitForEmoteEventInternal: KeyframeReached")
			fn() -- inferred equivalent call
		else
			lastTime = os.clock()
		end
	end)

	task.spawn(function()
		local elapsed = os.clock() - lastTime
		while running and elapsed < EmoteHelper.EMOTE_LOOP_WAIT_TIMEOUT do
			if FFlagEmoteHelperInjectableWait then
				EmoteHelper.wait(EmoteHelper.EMOTE_LOOP_WAIT_TIMEOUT - elapsed)
			else
				wait(EmoteHelper.EMOTE_LOOP_WAIT_TIMEOUT - elapsed)
			end

			elapsed = os.clock() - lastTime
		end
		if running then
			result:trace("EmoteHelper.waitForEmoteEventInternal: Timeout!")
			fn() -- inferred equivalent call
		end
	end)

	bindableEvent.Event:Wait()
	bindableEvent:Destroy()
	clearConnection(stoppedConnection) -- inferred equivalent call
	clearConnection(keyframeReachedConnection) -- inferred equivalent call

	if timeout then
		if FFlagEmoteHelperInjectableWait then
			EmoteHelper.wait(EmoteHelper.EMOTE_LOOP_TRANSITION_WAIT_TIME)
		else
			wait(EmoteHelper.EMOTE_LOOP_TRANSITION_WAIT_TIME)
		end
		local anyActiveDefaultChatTriggeredEmoteTrack2 = EmoteHelper.getAnyActiveDefaultChatTriggeredEmoteTrack(player)
		if anyActiveDefaultChatTriggeredEmoteTrack2 then
			waitForEmoteEventInternal(player, anyActiveDefaultChatTriggeredEmoteTrack2, timeout, callback)
		elseif callback then
			callback()
		end
	elseif callback then
		callback()
	end
end

function EmoteHelper.createEmoteFinishEvent(p, p2, p3)
	local bindableEvent = Instance.new("BindableEvent")

	local function fn()
		bindableEvent:Fire()
		bindableEvent:Destroy()
	end

	task.spawn(waitForEmoteEventInternal, p, p2, p3, fn)

	return bindableEvent.Event
end

return EmoteHelper