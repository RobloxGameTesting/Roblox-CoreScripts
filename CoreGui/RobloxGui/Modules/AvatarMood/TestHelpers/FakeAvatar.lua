local FakeInstance = require(script.Parent.FakeInstance)
local createFakeSignal = require(script.Parent.createFakeSignal)

local FakeAvatar = {}

function FakeAvatar.createTrack(animation, options)
	options = options or {}
	local track = {
		Animation = animation,
		Priority = nil,
		IsPlaying = false,
		Looped = options.looped or false,
		destroyed = false,
		playCount = 0,
		stopCount = 0,
		Stopped = createFakeSignal(),
		KeyframeReached = createFakeSignal(),
		_className = options.className or "AnimationTrack",
	}
	function track:IsA(className): boolean
		return className == self._className
	end
	function track:Play()
		self.IsPlaying = true
		self.playCount += 1
	end
	function track:Stop()
		self.IsPlaying = false
		self.stopCount += 1
	end
	function track:Destroy()
		self.destroyed = true
	end

	function track:finish()
		self.IsPlaying = false
		self.Stopped:Fire()
	end
	return track
end

function FakeAvatar.createAnimator()
	local animator = FakeInstance.new("Animator")
	animator.loadedTracks = {}
	animator.coreScriptTracks = {}
	animator.AnimationStreamTrackPlayed = createFakeSignal()
	function animator.LoadAnimation(p, animation)
		local track = FakeAvatar.createTrack(animation)
		table.insert(p.loadedTracks, track)
		return track
	end
	function animator.GetPlayingAnimationTracksCoreScript(p)
		return table.clone(p.coreScriptTracks)
	end
	return animator
end

function FakeAvatar.createHumanoid()
	local humanoid = FakeInstance.new("Humanoid")
	humanoid.EmoteTriggered = createFakeSignal()
	humanoid.playingTracks = {}
	function humanoid.GetPlayingAnimationTracks(p)
		return table.clone(p.playingTracks)
	end
	return humanoid
end

function FakeAvatar.createChatEmoteTrack(p)
	local stringValue = FakeInstance.new("StringValue", p)
	local animation = FakeInstance.new("Animation", p .. "Anim")
	animation:setParent(stringValue)
	local track = FakeAvatar.createTrack(animation)
	track.IsPlaying = true
	return track
end

function FakeAvatar.createMoodFolder(mood)
	local stringValue = FakeInstance.new("StringValue", "mood")
	local animation
	if mood then
		animation = FakeInstance.new("Animation", mood)
		animation:setParent(stringValue)
	end
	return stringValue, animation
end

function FakeAvatar.createCharacter(options)
	options = options or {}
	local model = FakeInstance.new("Model", "Character")
	local character = { model = model }

	character.head = FakeInstance.new("MeshPart", "Head")
	if options.faceControls ~= false then
		character.faceControls = FakeInstance.new("FaceControls")
		character.faceControls:setParent(character.head)
	end
	character.head:setParent(model)

	if options.humanoid ~= false then
		character.humanoid = FakeAvatar.createHumanoid()
		if options.animator ~= false then
			character.animator = FakeAvatar.createAnimator()
			character.animator:setParent(character.humanoid)
		end
		character.humanoid:setParent(model)
	end

	if options.animate ~= false then
		character.animate = FakeInstance.new("LocalScript", "Animate")
		if options.moodsEnabled then
			FakeInstance.new("BoolValue", "MoodsEnabled"):setParent(character.animate)
		end
		if options.mood ~= false then
			character.moodFolder, character.moodAnimation = FakeAvatar.createMoodFolder(options.mood or "Mood")
			character.moodFolder:setParent(character.animate)
		end
		character.animate:setParent(model)
	end

	return character
end

function FakeAvatar.createLocalPlayer()
	return { UserId = 1, Name = "LocalPlayer", Character = nil }
end

return FakeAvatar