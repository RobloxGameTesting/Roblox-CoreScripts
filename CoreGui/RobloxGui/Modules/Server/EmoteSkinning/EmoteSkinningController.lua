local Flags = script.Parent.Parent.Parent.Common.Flags
local FFlagEmoteSkinningDisableUseClassLookup = require(Flags.FFlagEmoteSkinningDisableUseClassLookup)

local FFlagEmoteSkinningDisableCleanupCharacterConnections = require(Flags.FFlagEmoteSkinningDisableCleanupCharacterConnections)
local FIntUGCEmoteSkinningDisableTranslationThresholdMillistuds = require(Flags.FIntUGCEmoteSkinningDisableTranslationThresholdMillistuds)

local EmoteSkinningController = {}

function EmoteSkinningController.new(data)
	local players = data.Players
	local insertService = data.InsertService
	local spawn = data.spawn or task.spawn
	local translationThreshold = data.translationThreshold
		or FIntUGCEmoteSkinningDisableTranslationThresholdMillistuds * 0.001

	local byAnimationId = {}

	local function getClipMetadata(animationId: string)
		if byAnimationId[animationId] then
			return byAnimationId[animationId]
		end

		local match = tonumber(animationId:match("%d+"))
		if not match then
			return nil
		end

		local success, result = pcall(function()
			return insertService:LoadAsset(match)
		end)

		if not success or not result then
			return nil
		end

		local animationClip = result:FindFirstChildWhichIsA("AnimationClip", true)
		if not animationClip then
			result:Destroy()
			return nil
		end

		local isUGCEmote = animationClip:GetAttribute("isUGCEmote")
		local maxPartTranslation = animationClip:GetAttribute("maxPartTranslation")

		result:Destroy()

		local v = {
			isUGCEmote = isUGCEmote == true,
			maxTranslation = typeof(maxPartTranslation) == "number" and maxPartTranslation or 0,
		}
		byAnimationId[animationId] = v
		return v
	end

	local function setAllJointsSkinning(character, enableSkinning: boolean)
		for _, descendant in character:GetDescendants() do
			if
				descendant:IsA("Motor6D")
				or descendant:IsA("AnimationConstraint")
				or descendant:IsA("BallSocketConstraint")
				or descendant:IsA("Weld")
				or descendant:IsA("RigidConstraint")
			then
				descendant.EnableSkinning = enableSkinning
			end
		end
	end

	local connections = {}
	local connections2 = {}

	local function clearActiveEmoteConnection(character) -- 3 equivalent calls inferred from this helper
		if connections[character] then
			connections[character]:Disconnect()
			connections[character] = nil
		end
	end

	local function clearAnimationPlayedConnection(character) -- 2 equivalent calls inferred from this helper
		if connections2[character] then
			connections2[character]:Disconnect()
			connections2[character] = nil
		end
	end

	local function onCharacterRemoving(character)
		clearActiveEmoteConnection(character) -- inferred equivalent call
		if FFlagEmoteSkinningDisableCleanupCharacterConnections then
			clearAnimationPlayedConnection(character) -- inferred equivalent call
		end
	end

	local function onAnimationPlayed(character, animationTrack) -- 1 equivalent call inferred from this helper
		local animation = animationTrack.Animation
		if not animation then
			return
		end

		local animationId = animation.AnimationId
		if animationId == "" then
			return
		end

		spawn(function()
			local clipMetadata = getClipMetadata(animationId)
			if not clipMetadata or not clipMetadata.isUGCEmote then
				return
			end
			if clipMetadata.maxTranslation <= translationThreshold then
				return
			end
			if not animationTrack.IsPlaying then
				return
			end

			clearActiveEmoteConnection(character) -- inferred equivalent call

			setAllJointsSkinning(character, false)

			connections[character] = animationTrack.Stopped:Connect(function()
				setAllJointsSkinning(character, true)
				clearActiveEmoteConnection(character) -- inferred equivalent call
			end)
		end)
	end

	local function onCharacterAdded(character)
		local animator

		if FFlagEmoteSkinningDisableUseClassLookup then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if not humanoid then
				return
			end

			animator = humanoid:FindFirstChildOfClass("Animator")
			if not animator then
				return
			end
		else
			local humanoid = character:WaitForChild("Humanoid")
			animator = humanoid:WaitForChild("Animator")
		end

		local animationPlayedConnection = animator.AnimationPlayed:Connect(function(animationTrack)
			onAnimationPlayed(character, animationTrack) -- inferred equivalent call
		end)

		if FFlagEmoteSkinningDisableCleanupCharacterConnections then
			clearAnimationPlayedConnection(character) -- inferred equivalent call
			connections2[character] = animationPlayedConnection
		end
	end

	local function onPlayerAdded(player)
		if player.Character then
			onCharacterAdded(player.Character)
		end
		player.CharacterAdded:Connect(onCharacterAdded)
		player.CharacterRemoving:Connect(onCharacterRemoving)
	end

	local v = {}

	function v.start()
		for _, player in players:GetPlayers() do
			spawn(onPlayerAdded, player)
		end
		players.PlayerAdded:Connect(onPlayerAdded)
	end

	v.onPlayerAdded = onPlayerAdded
	v.onCharacterAdded = onCharacterAdded
	v.onCharacterRemoving = onCharacterRemoving
	v.getClipMetadata = getClipMetadata

	function v.hasActiveEmote(key): boolean
		return connections[key] ~= nil
	end
	function v.hasAnimationPlayedConnection(key): boolean
		return connections2[key] ~= nil
	end

	return v
end

return EmoteSkinningController