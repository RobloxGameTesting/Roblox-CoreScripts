local loadStreamAnimationReplaceErrorsWithTelemetryFeature = game:GetEngineFeature("LoadStreamAnimationReplaceErrorsWithTelemetryFeature")
local Flags = script.Parent.Parent.Flags

local FFlagFacialAnimationStreamingClearTrackImprovementsV2 = require(Flags.FFlagFacialAnimationStreamingClearTrackImprovementsV2)

local FFlagFacialAnimationStreamingValidateAnimatorBeforeRemoving = require(Flags.FFlagFacialAnimationStreamingValidateAnimatorBeforeRemoving)

local FFlagFacialAnimationStreamingSearchForReplacementWhenRemovingAnimator = require(Flags.FFlagFacialAnimationStreamingSearchForReplacementWhenRemovingAnimator)
local FFlagStopStreamTrackOnDeath = require(Flags.FFlagStopStreamTrackOnDeath)

local FFlagFacialAnimationStreamingClearAllConnectionsFix2 = require(Flags.FFlagFacialAnimationStreamingClearAllConnectionsFix2)

local FFlagFacialAnimationStreamingClearCharacterConnections = require(Flags.FFlagFacialAnimationStreamingClearCharacterConnections)

local FFlagFacialAnimationStreamingIfNoDynamicHeadDisableA2C = require(Flags.FFlagFacialAnimationStreamingIfNoDynamicHeadDisableA2C)

local connections = {
	CharacterAdded = "CharacterAdded",
	CharacterRemoving = "CharacterRemoving",
	CharacterDescendantAdded = "CharacterDescendantAdded",
	CharacterDescendantRemoving = "CharacterDescendantRemoving",
	AnimatorDataModelReady = "AnimatorDataModelReady",
	PlayerEmoted = "PlayerEmoted",
	PlayerChatted = "PlayerChatted",
	EmoteFinished = "EmoteFinished",
	PlayerDied = "PlayerDied",
}

local list = {
	connections.CharacterDescendantAdded,
	connections.CharacterDescendantRemoving,
	connections.AnimatorDataModelReady,
	connections.PlayerEmoted,
	connections.EmoteFinished,
	connections.PlayerDied,
}

local v = FFlagFacialAnimationStreamingClearAllConnectionsFix2 or FFlagFacialAnimationStreamingClearCharacterConnections

local FacialAnimationStreamingPlayerTracker = {}
FacialAnimationStreamingPlayerTracker.Connections = connections

function FacialAnimationStreamingPlayerTracker.new(data)
	local players = data.Players
	local faceAnimatorService = data.FaceAnimatorService
	local emoteHelper = data.EmoteHelper
	local voiceChatServiceManager = data.VoiceChatServiceManager
	local log = data.log
	local wait = data.wait or wait
	local createStreamAnimation = data.createStreamAnimation or function()
		return Instance.new("TrackerStreamAnimation")
	end

	local byUserId = {}

	local dict = {}
	local dict2 = {}
	local dict3 = {}
	local dict4 = {}

	local charactersByUserId = {}

	local function playerTrace(text, player) -- 19 equivalent calls inferred from this helper
		local userId = ""
		local name = ""
		if player then
			if player.UserId then
				userId = tostring(player.UserId)
			end
			if player.Name then
				name = player.Name
			end
		end
		log:trace(string.format("%s {id: %s, name: %s}.", text, userId, name))
	end

	local function clearConnection(player, key) -- 17 equivalent calls inferred from this helper
		if dict2[player.UserId] and dict2[player.UserId][key] then
			dict2[player.UserId][key]:Disconnect()
			dict2[player.UserId][key] = nil
		end
	end

	local function clearAllConnections(player)
		if v then
			for _, connection in pairs(connections) do
				clearConnection(player, connection) -- inferred equivalent call
			end
		else
			for _, connection in ipairs(connections) do
				clearConnection(player, connection) -- inferred equivalent call
			end
		end

		dict2[player.UserId] = {}
	end

	local function clearCharacterAnimations(player)
		playerTrace("clearCharacterAnimations", player) -- inferred equivalent call
		if dict[player.UserId] then
			if FFlagFacialAnimationStreamingClearTrackImprovementsV2 then
				if dict[player.UserId].animationTrack then
					dict[player.UserId].animationTrack:Stop(0)
					dict[player.UserId].animationTrack = nil
				end
				if dict[player.UserId].animation then
					dict[player.UserId].animation = nil
				end
			else
				if dict[player.UserId].animation then
					dict[player.UserId].animation:Destroy()
					dict[player.UserId].animation = nil
				end
				if dict[player.UserId].animationTrack then
					dict[player.UserId].animationTrack:Stop(0)
					dict[player.UserId].animationTrack:Destroy()
					dict[player.UserId].animationTrack = nil
				end
			end

			dict[player.UserId] = nil
		end
	end

	local function getPlayerFaceControls(player): Instance?
		if player and player.Character then
			return player.Character:FindFirstChildWhichIsA("FaceControls", true)
		end

		return nil
	end

	local function getPlayerHumanoid(player): Instance? -- 2 equivalent calls inferred from this helper
		if player.Character then
			return player.Character:FindFirstChildOfClass("Humanoid")
		end

		return nil
	end

	local function getPlayerAnimator(player): Instance? -- 1 equivalent call inferred from this helper
		local playerHumanoid = getPlayerHumanoid(player) -- inferred equivalent call
		if playerHumanoid then
			return playerHumanoid:FindFirstChildOfClass("Animator")
		end

		return nil
	end

	local function pauseStreamingAnimationForPlayer(player) -- 4 equivalent calls inferred from this helper
		if dict[player.UserId] and dict[player.UserId].animationTrack then
			playerTrace("Pausing facial streaming animations...", player) -- inferred equivalent call

			dict[player.UserId].animationTrack:AdjustWeight(0.1, 0.5)
		end
	end

	local function resumeStreamingAnimationForPlayer(player) -- 2 equivalent calls inferred from this helper
		if dict[player.UserId] and dict[player.UserId].animationTrack then
			playerTrace("Resuming facial streaming animations...", player) -- inferred equivalent call
			dict[player.UserId].animationTrack:AdjustWeight(1, 0.5)
		end
	end

	local function handleEmote(player, p, p2)
		playerTrace(string.format("handleEmote {isChatTriggered:%s}", tostring(p2)), player) -- inferred equivalent call
		if p then
			clearConnection(player, connections.EmoteFinished) -- inferred equivalent call
			pauseStreamingAnimationForPlayer(player) -- inferred equivalent call

			dict2[player.UserId][connections.EmoteFinished] = emoteHelper.createEmoteFinishEvent(
				player,
				p,
				p2
			)
				:Connect(function()
					clearConnection(player, connections.EmoteFinished) -- inferred equivalent call

					if faceAnimatorService.AudioAnimationEnabled or faceAnimatorService.VideoAnimationEnabled then
						resumeStreamingAnimationForPlayer(player) -- inferred equivalent call
					else
						pauseStreamingAnimationForPlayer(player) -- inferred equivalent call
					end
				end)
		end
	end

	local function onPlayerChatted(player, message)
		if getPlayerHumanoid(player) then -- inferred equivalent call
			local text
			if string.sub(message, 1, 3) == "/e " then
				text = string.sub(message, 4)
			elseif string.sub(message, 1, 7) == "/emote " then
				text = string.sub(message, 8)
			end

			if text and emoteHelper.LegacyDefaultEmotes[text] then
				wait(emoteHelper.EMOTE_LOOP_TRANSITION_WAIT_TIME)
				local anyActiveDefaultChatTriggeredEmoteTrack = emoteHelper.getAnyActiveDefaultChatTriggeredEmoteTrack(player)
				if anyActiveDefaultChatTriggeredEmoteTrack then
					handleEmote(player, anyActiveDefaultChatTriggeredEmoteTrack, true)
				end
			end
		end
	end

	local function onAnimatorAdded(player, instance)
		if not instance then
			return
		end

		if not instance.Parent or not instance.Parent:IsA("Humanoid") then
			return
		end

		if dict[player.UserId] then
			playerTrace("onAnimatorAdded already done; skipping", player) -- inferred equivalent call
			return
		end

		clearConnection(player, connections.AnimatorDataModelReady) -- inferred equivalent call

		local function fn()
			local v = {}
			v.animation = createStreamAnimation()
			if game:GetEngineFeature("UseNewLoadStreamAnimationAPI") then
				v.animationTrack = instance:LoadStreamAnimationV2(v.animation, player)
			else
				v.animationTrack = instance:LoadStreamAnimation(v.animation)
			end

			if loadStreamAnimationReplaceErrorsWithTelemetryFeature and not v.animationTrack then
				return
			end

			v.animationTrack.Priority = Enum.AnimationPriority.Idle
			v.animationTrack:Play(0.1, 1)

			dict[player.UserId] = v
			local audioAnimationEnabled = faceAnimatorService.AudioAnimationEnabled
				or faceAnimatorService.VideoAnimationEnabled
			if player == players.LocalPlayer and not audioAnimationEnabled then
				pauseStreamingAnimationForPlayer(player) -- inferred equivalent call
			end

			if FFlagFacialAnimationStreamingValidateAnimatorBeforeRemoving then
				dict3[player.UserId] = instance
			end
		end

		if instance:IsDescendantOf(game) then
			fn()
		else
			dict2[player.UserId][connections.AnimatorDataModelReady] = instance.AncestryChanged:Connect(
				function(_, _)
					if instance:IsDescendantOf(game) then
						clearConnection(player, connections.AnimatorDataModelReady) -- inferred equivalent call
						fn()
					end
				end
			)
		end
	end

	local function onHumanoidAdded(player, p)
		if not p then
			return
		end

		clearConnection(player, connections.PlayerEmoted) -- inferred equivalent call
		dict2[player.UserId][connections.PlayerEmoted] = p.EmoteTriggered:Connect(
			function(flag, p)
				if flag then
					handleEmote(player, p, false)
				end
			end
		)

		if FFlagStopStreamTrackOnDeath then
			clearConnection(player, connections.PlayerDied) -- inferred equivalent call
			dict2[player.UserId][connections.PlayerDied] = p.Died:Connect(function()
				clearCharacterAnimations(player)
			end)
		end
	end

	local function onFaceControlsAdded(player, p)
		assert(FFlagFacialAnimationStreamingIfNoDynamicHeadDisableA2C)

		if player ~= players.LocalPlayer then
			return
		end

		if dict4[player.UserId] ~= nil and p == dict4[player.UserId] then
			return
		end

		dict4[player.UserId] = p

		if dict4[player.UserId] then
			if voiceChatServiceManager and voiceChatServiceManager.localMuted == false then
				playerTrace("FaceControls found -> enabling A2C (Mic is ON)...", player) -- inferred equivalent call
				faceAnimatorService.AudioAnimationEnabled = true
			else
				playerTrace("FaceControls found -> won't enable A2C (Mic is MUTED)...", player) -- inferred equivalent call
			end
		elseif faceAnimatorService.AudioAnimationEnabled then
			playerTrace("FaceControls NOT found -> disabling A2C...", player) -- inferred equivalent call

			faceAnimatorService.AudioAnimationEnabled = false
		else
			playerTrace("FaceControls NOT found -> won't disable A2C (already is disabled)...", player) -- inferred equivalent call
		end
	end

	local function onCharacterDescendantAdded(player, instance)
		if instance:IsDescendantOf(game) then
			if instance:IsA("Animator") then
				onAnimatorAdded(player, instance)
			elseif instance:IsA("Humanoid") then
				onHumanoidAdded(player, instance)
			elseif
				FFlagFacialAnimationStreamingIfNoDynamicHeadDisableA2C
				and instance:IsA("MeshPart")
				and instance.Name == "Head"
			then
				onFaceControlsAdded(player, getPlayerFaceControls(player))
			elseif FFlagFacialAnimationStreamingIfNoDynamicHeadDisableA2C and instance:IsA("FaceControls") then
				onFaceControlsAdded(player, instance)
			end
		end
	end

	local function onCharacterDescendantRemoving(player, instance)
		if instance:IsA("Animator") then
			if FFlagFacialAnimationStreamingValidateAnimatorBeforeRemoving then
				if instance == dict3[player.UserId] then
					clearConnection(player, connections.AnimatorDataModelReady) -- inferred equivalent call
					clearCharacterAnimations(player)
					dict3[player.UserId] = nil

					if FFlagFacialAnimationStreamingSearchForReplacementWhenRemovingAnimator then
						local playerAnimator = getPlayerAnimator(player) -- inferred equivalent call
						if playerAnimator then
							onAnimatorAdded(player, playerAnimator)
						end
					end
				end
			else
				clearConnection(player, connections.AnimatorDataModelReady) -- inferred equivalent call
				clearCharacterAnimations(player)
			end
		elseif instance:IsA("Humanoid") then
			clearConnection(player, connections.PlayerEmoted) -- inferred equivalent call
			if FFlagStopStreamTrackOnDeath then
				clearConnection(player, connections.PlayerDied) -- inferred equivalent call
			end
		elseif
			FFlagFacialAnimationStreamingIfNoDynamicHeadDisableA2C
			and (instance:IsA("MeshPart") and instance.Name == "Head" or instance:IsA("FaceControls"))
		then
			onFaceControlsAdded(player, getPlayerFaceControls(player))
		end
	end

	local function onCharacterAdded(player, character)
		playerTrace("Player character added", player) -- inferred equivalent call

		if FFlagFacialAnimationStreamingClearCharacterConnections then
			charactersByUserId[player.UserId] = character
		end

		clearConnection(player, connections.CharacterDescendantAdded) -- inferred equivalent call
		clearConnection(player, connections.CharacterDescendantRemoving) -- inferred equivalent call

		dict2[player.UserId][connections.CharacterDescendantAdded] = character.DescendantAdded:Connect(
			function(descendant)
				onCharacterDescendantAdded(player, descendant)
			end
		)
		dict2[player.UserId][connections.CharacterDescendantRemoving] = character.DescendantRemoving:Connect(
			function(descendant)
				onCharacterDescendantRemoving(player, descendant)
			end
		)

		if FFlagFacialAnimationStreamingIfNoDynamicHeadDisableA2C then
			onFaceControlsAdded(player, getPlayerFaceControls(player))
		end

		onHumanoidAdded(player, getPlayerHumanoid(player))

		onAnimatorAdded(player, getPlayerAnimator(player))
	end

	local function onCharacterRemoving(player, character)
		playerTrace("Player character removing", player) -- inferred equivalent call

		if FFlagFacialAnimationStreamingClearCharacterConnections then
			local character2 = charactersByUserId[player.UserId]
			if character2 ~= nil and character ~= character2 then
				playerTrace("Ignoring removal of a character that is no longer bound", player) -- inferred equivalent call
				return
			end
			charactersByUserId[player.UserId] = nil
			for _, item in list do
				clearConnection(player, item) -- inferred equivalent call
			end
		elseif FFlagFacialAnimationStreamingClearAllConnectionsFix2 then
			clearConnection(player, connections.CharacterDescendantAdded) -- inferred equivalent call
			clearConnection(player, connections.CharacterDescendantRemoving) -- inferred equivalent call
		else
			clearAllConnections(player)
		end

		clearCharacterAnimations(player)
	end

	local function playerUpdate(player)
		playerTrace("Player update", player) -- inferred equivalent call

		local entry = byUserId[player.UserId]

		if v and entry and dict[player.UserId] then
			playerTrace("Player already setup", player) -- inferred equivalent call
			return
		end

		clearAllConnections(player)

		if entry then
			if not v and dict[player.UserId] then
				playerTrace("Player already setup", player) -- inferred equivalent call
				return
			end
			playerTrace("Player update - joined", player) -- inferred equivalent call

			if player.Character then
				onCharacterAdded(player, player.Character)
			end

			dict2[player.UserId][connections.CharacterAdded] = player.CharacterAdded:Connect(
				function(character)
					onCharacterAdded(player, character)
				end
			)
			dict2[player.UserId][connections.CharacterRemoving] = player.CharacterRemoving:Connect(
				function(character)
					onCharacterRemoving(player, character)
				end
			)
			dict2[player.UserId][connections.PlayerChatted] = player.Chatted:Connect(function(message)
				onPlayerChatted(player, message)
			end)
		else
			playerTrace("Player update - left", player) -- inferred equivalent call

			clearCharacterAnimations(player)

			if FFlagFacialAnimationStreamingClearCharacterConnections then
				dict2[player.UserId] = nil
				dict3[player.UserId] = nil
				dict4[player.UserId] = nil
				charactersByUserId[player.UserId] = nil
			end
		end
	end

	local v2 = {}

	function v2.setPlayerJoinedGame(player, playerJoinedGame: boolean)
		byUserId[player.UserId] = if playerJoinedGame then true else nil
		playerUpdate(player)
	end

	function v2.joinAllExistingPlayers()
		for _, player in ipairs(players:GetPlayers()) do
			v2.setPlayerJoinedGame(player, true)
		end

		players.PlayerRemoving:Connect(function(player)
			playerTrace("Player leaving game", player) -- inferred equivalent call
			v2.setPlayerJoinedGame(player, false)
		end)

		players.PlayerAdded:Connect(function(player)
			playerTrace("Player joining game", player) -- inferred equivalent call
			v2.setPlayerJoinedGame(player, true)
		end)
	end

	function v2.leaveAllPlayers()
		for _, player in ipairs(players:GetPlayers()) do
			v2.setPlayerJoinedGame(player, false)
		end
	end

	v2.playerUpdate = playerUpdate

	function v2.toggleMute(key, p)
		if dict[key] and dict[key].animationTrack then
			dict[key].animationTrack:TogglePause(p)
		end
	end

	function v2.updateStreamTrackStatus()
		local localPlayer = players.LocalPlayer
		if not localPlayer then
			return
		end

		if faceAnimatorService.AudioAnimationEnabled or faceAnimatorService.VideoAnimationEnabled then
			resumeStreamingAnimationForPlayer(localPlayer) -- inferred equivalent call
		else
			pauseStreamingAnimationForPlayer(localPlayer) -- inferred equivalent call
		end
	end

	v2.getPlayerFaceControls = getPlayerFaceControls

	function v2.getStreamTrack(key)
		local entry = dict[key]
		return if entry then entry.animationTrack else nil
	end

	function v2.getConnectionCount(key)
		local count = 0
		for _ in dict2[key] or {} do
			count += 1
		end
		return count
	end

	function v2.getTrackedAnimator(key)
		return dict3[key]
	end

	function v2.hasPlayerState(key): boolean
		return dict2[key] ~= nil
			or dict3[key] ~= nil
			or dict4[key] ~= nil
			or charactersByUserId[key] ~= nil
			or dict[key] ~= nil
	end

	return v2
end

return FacialAnimationStreamingPlayerTracker