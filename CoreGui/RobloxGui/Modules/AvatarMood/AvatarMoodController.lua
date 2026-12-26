local config = {
	EmoteStopped = "currentEmoteTrackStopped",
	EmoteKeyframeReached = "emoteKeyframeReached",
	AnimationInstanceChanged = "animationInstanceChanged",
	EmoteTriggered = "localEmote",
	AnimateScriptAdded = "animateScriptAdded",
	AnimateScriptMoodAdded = "animateScriptMoodAdded",
	AnimateScriptMoodRemoved = "animateScriptMoodRemoved",
	MoodChildAdded = "moodChildAdded",
	HeadChildAdded = "headChildAdded",
	CharacterHumanoidAdded = "characterHumanoidAdded",
	HumanoidAnimatorAdded = "humanoidAnimatorAdded",
	CharacterChildAdded = "characterChildAdded",
	CharacterChildRemoved = "characterChildRemoved",
	DescendantAdded = "DescendantAdded",
	DescendantRemoving = "DescendantRemoving",
	AnimationStreamTrackPlayed = "AnimationStreamTrackPlayed",
	StreamTrackStopped = "StreamTrackStopped",
}

local set = {
	wave = true,
	point = true,
	dance = true,
	dance2 = true,
	dance3 = true,
	laugh = true,
	cheer = true,
}

local AvatarMoodController = {}
AvatarMoodController.EMOTE_LOOP_TRANSITION_TIME = 0.3
AvatarMoodController.MOOD_START_DELAY = 0.1

function AvatarMoodController.new(data)
	local localPlayer = data.localPlayer
	local wait = data.wait or wait
	local delay = data.delay or task.delay

	local animation
	local track
	local priority = Enum.AnimationPriority.Core
	local track2
	local isEnabled = true
	local emoteTriggered = false

	local connections = ({})

	local function getPlayerHumanoid(player): Instance? -- 1 equivalent call inferred from this helper
		if player.Character then
			return player.Character:FindFirstChildOfClass("Humanoid")
		end

		return nil
	end

	local function getPlayerAnimator(player): Instance? -- 2 equivalent calls inferred from this helper
		local playerHumanoid = getPlayerHumanoid(player) -- inferred equivalent call
		if playerHumanoid then
			return playerHumanoid:FindFirstChildOfClass("Animator")
		end

		return nil
	end

	local function switchPriority(p) -- 9 equivalent calls inferred from this helper
		priority = p
		if track then
			track.Priority = priority
		end
	end

	local function disconnectAndRemoveConnection(key) -- 47 equivalent calls inferred from this helper
		if connections[key] ~= nil then
			connections[key]:Disconnect()
			connections[key] = nil
		end
	end

	local function resumeMoodAfterEmote()
		track2 = nil
		if track ~= nil then
			track:Play()
		end
		disconnectAndRemoveConnection("currentEmoteTrackStopped") -- inferred equivalent call
		disconnectAndRemoveConnection("emoteKeyframeReached") -- inferred equivalent call
	end

	local function onEmoteTriggered(flag, p)
		if not isEnabled or track == nil then
			return
		end

		if flag and p then
			track:Stop()
			track2 = p
			emoteTriggered = true
			disconnectAndRemoveConnection("currentEmoteTrackStopped") -- inferred equivalent call
			disconnectAndRemoveConnection("emoteKeyframeReached") -- inferred equivalent call

			connections.currentEmoteTrackStopped = track2.Stopped:Connect(function()
				track2 = nil
				if track ~= nil then
					track:Play()
				end

				disconnectAndRemoveConnection(config.EmoteStopped) -- inferred equivalent call
				disconnectAndRemoveConnection(config.EmoteKeyframeReached) -- inferred equivalent call

				emoteTriggered = false
			end)

			connections.emoteKeyframeReached = track2.KeyframeReached:Connect(function(keyframeName)
				if keyframeName == "End" and not track2.Looped then
					track2 = nil
					if track ~= nil then
						track:Play()
					end

					disconnectAndRemoveConnection(config.EmoteStopped) -- inferred equivalent call
					disconnectAndRemoveConnection(config.EmoteKeyframeReached) -- inferred equivalent call

					emoteTriggered = false
				end
			end)
		end
	end

	local function checkEmotePlaying(humanoid)
		local playingAnimationTracks = humanoid:GetPlayingAnimationTracks()
		local flag = false

		for _, playingAnimationTrack in pairs(playingAnimationTracks) do
			if not playingAnimationTrack.IsPlaying then
				continue
			end
			if playingAnimationTrack.Animation.Parent and set[playingAnimationTrack.Animation.Parent.Name] then
				disconnectAndRemoveConnection("currentEmoteTrackStopped") -- inferred equivalent call
				disconnectAndRemoveConnection("emoteKeyframeReached") -- inferred equivalent call

				track2 = playingAnimationTrack
				emoteTriggered = false
				track:Stop()

				connections.currentEmoteTrackStopped = track2.Stopped:Connect(function()
					wait(0.3)
					if not checkEmotePlaying(humanoid) and not emoteTriggered then
						track2 = nil
						if track ~= nil then
							track:Play()
						end

						disconnectAndRemoveConnection(config.EmoteStopped) -- inferred equivalent call
						disconnectAndRemoveConnection(config.EmoteKeyframeReached) -- inferred equivalent call
					end
				end)

				connections.emoteKeyframeReached = track2.KeyframeReached:Connect(
					function(keyframeName)
						if keyframeName == "End" then
							wait(0.3)
							if not checkEmotePlaying(humanoid) and not emoteTriggered then
								track2 = nil
								if track ~= nil then
									track:Play()
								end

								disconnectAndRemoveConnection(config.EmoteStopped) -- inferred equivalent call
								disconnectAndRemoveConnection(config.EmoteKeyframeReached) -- inferred equivalent call
							end
						end
					end
				)
				flag = true
			end
		end

		return flag
	end

	local function stopAndDestroyCurrentMoodTrack() -- 6 equivalent calls inferred from this helper
		if track ~= nil then
			track:Stop()
			track:Destroy()
			track = nil
		end
	end

	local function stopAndDestroyCurrentMoodTrackConnections()
		stopAndDestroyCurrentMoodTrack() -- inferred equivalent call
		disconnectAndRemoveConnection("currentEmoteTrackStopped") -- inferred equivalent call
		disconnectAndRemoveConnection("emoteKeyframeReached") -- inferred equivalent call
		disconnectAndRemoveConnection("animationInstanceChanged") -- inferred equivalent call
		disconnectAndRemoveConnection("localEmote") -- inferred equivalent call
		animation = nil
	end

	local function updateCharacterMoodOnAnimatorAdded(_, _, humanoid, animator) -- 2 equivalent calls inferred from this helper
		track = animator:LoadAnimation(animation)
		track.Priority = priority

		delay(0.1, function()
			if track2 == nil and animation then
				if not track then
					track = animator:LoadAnimation(animation)
				end
				if track then
					track.Priority = priority
					track:Play()
				end
			end
			disconnectAndRemoveConnection("localEmote") -- inferred equivalent call

			connections.localEmote = humanoid.EmoteTriggered:Connect(onEmoteTriggered)
		end)
	end

	local function updateCharacterMoodOnHumanoidAdded(_, _, humanoid)
		local animator = humanoid:FindFirstChild("Animator")
		if animator then
			updateCharacterMoodOnAnimatorAdded(nil, nil, humanoid, animator) -- inferred equivalent call
		end

		if connections.humanoidAnimatorAdded then
			disconnectAndRemoveConnection("humanoidAnimatorAdded") -- inferred equivalent call
		end

		connections.humanoidAnimatorAdded = humanoid.ChildAdded:Connect(function(child)
			if child.Name == "Animator" then
				updateCharacterMoodOnAnimatorAdded(nil, nil, humanoid, child) -- inferred equivalent call
			end
		end)
	end

	local function updateCharacterMood(character, p)
		if character == nil or p == nil or not isEnabled then
			return
		end

		if connections.animationInstanceChanged then
			disconnectAndRemoveConnection("animationInstanceChanged") -- inferred equivalent call
		end

		if connections.characterHumanoidAdded then
			disconnectAndRemoveConnection("characterHumanoidAdded") -- inferred equivalent call
		end
		stopAndDestroyCurrentMoodTrack() -- inferred equivalent call

		animation = p
		connections.animationInstanceChanged = animation.Changed:Connect(
			function(_)
				updateCharacterMood(character, p)
			end
		)

		local humanoid = character:FindFirstChildWhichIsA("Humanoid")
		if humanoid then
			updateCharacterMoodOnHumanoidAdded(character, p, humanoid)
		end

		connections.characterHumanoidAdded = character.ChildAdded:Connect(function(humanoid2)
			if humanoid2:IsA("Humanoid") then
				updateCharacterMoodOnHumanoidAdded(character, p, humanoid)
			end
		end)
	end

	local function initAvatarMood(instance)
		local moodsEnabled = instance:FindFirstChild("MoodsEnabled")
		disconnectAndRemoveConnection("animateScriptMoodAdded") -- inferred equivalent call
		disconnectAndRemoveConnection("animateScriptMoodRemoved") -- inferred equivalent call

		if moodsEnabled then
			isEnabled = false
			return
		end

		local mood = instance:FindFirstChild("mood")

		if mood then
			if #mood:GetChildren() > 0 then
				updateCharacterMood(localPlayer.Character, mood:FindFirstChildWhichIsA("Animation"))
			end
			disconnectAndRemoveConnection("moodChildAdded") -- inferred equivalent call

			connections.moodChildAdded = mood.ChildAdded:Connect(function(animation)
				if animation:IsA("Animation") then
					updateCharacterMood(localPlayer.Character, animation)
				end
			end)
		else
			stopAndDestroyCurrentMoodTrack() -- inferred equivalent call
			disconnectAndRemoveConnection(config.EmoteStopped) -- inferred equivalent call
			disconnectAndRemoveConnection(config.EmoteKeyframeReached) -- inferred equivalent call
			disconnectAndRemoveConnection(config.AnimationInstanceChanged) -- inferred equivalent call
			disconnectAndRemoveConnection(config.EmoteTriggered) -- inferred equivalent call
			animation = nil
		end

		connections.animateScriptMoodAdded = instance.ChildAdded:Connect(function(child)
			if child.Name == "mood" then
				if #child:GetChildren() > 0 then
					local entry = child:GetChildren()[1]
					updateCharacterMood(localPlayer.Character, entry)
				end
				disconnectAndRemoveConnection("moodChildAdded") -- inferred equivalent call

				connections.moodChildAdded = child.ChildAdded:Connect(function(child)
					updateCharacterMood(localPlayer.Character, child)
				end)
			elseif child.Name == "MoodsEnabled" then
				isEnabled = false
			end
		end)

		connections.animateScriptMoodRemoved = instance.ChildRemoved:Connect(function(child)
			if child.Name == "mood" then
				local mood = instance:FindFirstChild("mood")
				if mood then
					updateCharacterMood(localPlayer.Character, mood:FindFirstChildWhichIsA("Animation"))
				else
					stopAndDestroyCurrentMoodTrack() -- inferred equivalent call
					disconnectAndRemoveConnection(config.EmoteStopped) -- inferred equivalent call
					disconnectAndRemoveConnection(config.EmoteKeyframeReached) -- inferred equivalent call
					disconnectAndRemoveConnection(config.AnimationInstanceChanged) -- inferred equivalent call
					disconnectAndRemoveConnection(config.EmoteTriggered) -- inferred equivalent call
					animation = nil
				end
			end
		end)
	end

	local function waitForAnimateScript()
		local animate = localPlayer.Character:FindFirstChild("Animate")
		if animate then
			initAvatarMood(animate)
		end
		disconnectAndRemoveConnection("animateScriptAdded") -- inferred equivalent call

		connections.animateScriptAdded = localPlayer.Character.ChildAdded:Connect(function(child)
			if child.Name == "Animate" then
				initAvatarMood(child)
			end
		end)
	end

	local function onHeadAdded(instance)
		if instance:FindFirstChildWhichIsA("FaceControls") then
			waitForAnimateScript()
		end
		disconnectAndRemoveConnection("headChildAdded") -- inferred equivalent call

		connections.headChildAdded = instance.ChildAdded:Connect(function(faceControls)
			if faceControls:IsA("FaceControls") then
				waitForAnimateScript()
			end
		end)
	end

	local function syncWithStreamTrack(p)
		disconnectAndRemoveConnection("StreamTrackStopped") -- inferred equivalent call

		switchPriority(Enum.AnimationPriority.Idle) -- inferred equivalent call

		connections.StreamTrackStopped = p.Stopped:Connect(function()
			disconnectAndRemoveConnection("StreamTrackStopped") -- inferred equivalent call

			switchPriority(Enum.AnimationPriority.Core) -- inferred equivalent call
		end)
	end

	local function onAnimatorAdded(animator)
		disconnectAndRemoveConnection("AnimationStreamTrackPlayed") -- inferred equivalent call

		connections.AnimationStreamTrackPlayed = animator.AnimationStreamTrackPlayed:Connect(function(p)
			disconnectAndRemoveConnection(config.StreamTrackStopped) -- inferred equivalent call

			switchPriority(Enum.AnimationPriority.Idle) -- inferred equivalent call

			connections[config.StreamTrackStopped] = p.Stopped:Connect(function()
				disconnectAndRemoveConnection("StreamTrackStopped") -- inferred equivalent call

				switchPriority(Enum.AnimationPriority.Core) -- inferred equivalent call
			end)
		end)

		local playingAnimationTracksCoreScript = animator:GetPlayingAnimationTracksCoreScript()
		local foundAnimationStreamTrack
		for _, animationStreamTrack in playingAnimationTracksCoreScript do
			if animationStreamTrack:IsA("AnimationStreamTrack") then
				foundAnimationStreamTrack = animationStreamTrack
				break
			end
		end

		if foundAnimationStreamTrack then
			disconnectAndRemoveConnection(config.StreamTrackStopped) -- inferred equivalent call

			switchPriority(Enum.AnimationPriority.Idle) -- inferred equivalent call

			connections[config.StreamTrackStopped] = foundAnimationStreamTrack.Stopped:Connect(function()
				disconnectAndRemoveConnection("StreamTrackStopped") -- inferred equivalent call

				switchPriority(Enum.AnimationPriority.Core) -- inferred equivalent call
			end)
		else
			switchPriority(Enum.AnimationPriority.Core) -- inferred equivalent call
		end
	end

	local function onAnimatorRemoving(player, _)
		disconnectAndRemoveConnection("AnimationStreamTrackPlayed") -- inferred equivalent call
		disconnectAndRemoveConnection("StreamTrackStopped") -- inferred equivalent call

		switchPriority(Enum.AnimationPriority.Core) -- inferred equivalent call
		local playerAnimator = getPlayerAnimator(player) -- inferred equivalent call
		if playerAnimator then
			onAnimatorAdded(playerAnimator)
		end
	end

	local function onCharacterAdded(localPlayer, instance)
		local head = instance:FindFirstChild("Head")
		if head then
			onHeadAdded(head)
		end

		connections.characterChildAdded = instance.ChildAdded:Connect(function(child)
			if child.Name == "Head" then
				onHeadAdded(child)
			end
		end)

		connections.characterChildRemoved = instance.ChildRemoved:Connect(function(child)
			if child.Name == "Head" then
				stopAndDestroyCurrentMoodTrack() -- inferred equivalent call
				local head = instance:FindFirstChild("Head")
				if head then
					onHeadAdded(head)
				end
			end
		end)

		connections.DescendantAdded = instance.DescendantAdded:Connect(function(animator)
			if animator:IsA("Animator") then
				onAnimatorAdded(animator)
			end
		end)
		local animator = instance:FindFirstChildWhichIsA("Animator", true)
		if animator then
			onAnimatorAdded(animator)
		end

		connections.DescendantRemoving = instance.DescendantRemoving:Connect(function(animator)
			if animator:IsA("Animator") then
				disconnectAndRemoveConnection(config.AnimationStreamTrackPlayed) -- inferred equivalent call
				disconnectAndRemoveConnection(config.StreamTrackStopped) -- inferred equivalent call

				switchPriority(Enum.AnimationPriority.Core) -- inferred equivalent call
				local playerAnimator = getPlayerAnimator(localPlayer) -- inferred equivalent call
				if playerAnimator then
					onAnimatorAdded(playerAnimator)
				end
			end
		end)
	end

	local functions = {}

	function functions.onCharacterAdded(instance)
		onCharacterAdded(localPlayer, instance)
	end

	function functions.onCharacterRemoving(_)
		stopAndDestroyCurrentMoodTrack() -- inferred equivalent call
		for _, connection in pairs(connections) do
			if connection then
				connection:Disconnect()
			end
		end
		table.clear(connections)
	end

	function functions.onChatted(text)
		if not isEnabled or track == nil then
			return
		end

		if localPlayer.Character then
			local humanoid = localPlayer.Character:FindFirstChildWhichIsA("Humanoid")
			if humanoid then
				local text2 = ""
				if string.sub(text, 1, 3) == "/e " then
					text2 = string.sub(text, 4)
				elseif string.sub(text, 1, 7) == "/emote " then
					text2 = string.sub(text, 8)
				end

				if set[text2] then
					wait(0.3)
					checkEmotePlaying(humanoid)
				end
			end
		end
	end

	function functions.getMoodTrack()
		return track
	end
	function functions.getMoodPriority()
		return priority
	end
	function functions.isEnabled()
		return isEnabled
	end
	function functions.getConnectionCount()
		local count = 0
		for _ in connections do
			count += 1
		end
		return count
	end

	return functions
end

return AvatarMoodController