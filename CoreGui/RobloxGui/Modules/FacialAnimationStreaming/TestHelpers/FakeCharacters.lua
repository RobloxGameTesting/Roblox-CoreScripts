local FakeInstance = require(script.Parent.FakeInstance)
local createFakeSignal = require(script.Parent.createFakeSignal)

local FakeCharacters = {}

function FakeCharacters.createStreamTrack()
	local streamTrack = {
		Priority = nil,
		weight = nil,
		playing = false,
		paused = false,
		destroyed = false,
		stopCount = 0,
		adjustWeightCalls = {},
	}
	function streamTrack:Play(_, weight)
		self.playing = true
		self.weight = weight
	end
	function streamTrack:Stop()
		self.playing = false
		self.stopCount += 1
	end
	function streamTrack:AdjustWeight(weight)
		self.weight = weight
		table.insert(self.adjustWeightCalls, weight)
	end
	function streamTrack:TogglePause(paused)
		self.paused = paused
	end
	function streamTrack:Destroy()
		self.destroyed = true
	end
	return streamTrack
end

function FakeCharacters.createAnimator()
	local animator = FakeInstance.new("Animator")
	animator.loadedTracks = {}
	local function load() -- 2 equivalent calls inferred from this helper
		local streamTrack = FakeCharacters.createStreamTrack()
		table.insert(animator.loadedTracks, streamTrack)
		return streamTrack
	end
	function animator:LoadStreamAnimation(_)
		return load() -- inferred equivalent call
	end

	function animator:LoadStreamAnimationV2(_, _)
		return load() -- inferred equivalent call
	end

	return animator
end

function FakeCharacters.createHumanoid()
	local humanoid = FakeInstance.new("Humanoid")
	humanoid.EmoteTriggered = createFakeSignal()
	humanoid.Died = createFakeSignal()
	return humanoid
end

function FakeCharacters.createCharacter(options)
	options = options or {}
	local model = FakeInstance.new("Model", "Character")

	local meshPart = FakeInstance.new("MeshPart", "Head")
	meshPart:setParent(model)
	local faceControls
	if options.faceControls then
		faceControls = FakeInstance.new("FaceControls")
		faceControls:setParent(meshPart)
	end

	local humanoid, animator
	if options.humanoid ~= false then
		humanoid = FakeCharacters.createHumanoid()
		humanoid:setParent(model)
		if options.animator ~= false then
			animator = FakeCharacters.createAnimator()
			animator:setParent(humanoid)
		end
	end

	return {
		model = model,
		head = meshPart,
		faceControls = faceControls,
		humanoid = humanoid,
		animator = animator,
	}
end

function FakeCharacters.createPlayer(userId, name)
	return {
		UserId = userId,
		Name = name or "Player" .. tostring(userId),
		Character = nil,
		CharacterAdded = createFakeSignal(),
		CharacterRemoving = createFakeSignal(),
		Chatted = createFakeSignal(),
	}
end

function FakeCharacters.spawn(self, p, parent)
	p.model:setParent(parent)
	self.Character = p.model
	self.CharacterAdded:Fire(p.model)
end

function FakeCharacters.despawn(self)
	local character = self.Character
	if character then
		self.CharacterRemoving:Fire(character)
		self.Character = nil
		character:setParent(nil)
	end
end

function FakeCharacters.createPlayersService()
	local playersService = {
		LocalPlayer = nil,
		_players = {},
		PlayerAdded = createFakeSignal(),
		PlayerRemoving = createFakeSignal(),
	}
	function playersService:GetPlayers()
		return table.clone(self._players)
	end
	function playersService:addPlayer(player)
		table.insert(self._players, player)
		self.PlayerAdded:Fire(player)
	end
	function playersService:removePlayer(player)
		self.PlayerRemoving:Fire(player)
		local index = table.find(self._players, player)
		if index then
			table.remove(self._players, index)
		end
	end
	return playersService
end

return FakeCharacters