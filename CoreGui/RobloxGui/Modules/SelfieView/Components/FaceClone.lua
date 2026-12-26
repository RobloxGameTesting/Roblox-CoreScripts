local CorePackages = game:GetService("CorePackages")
local ModelUtils = require(script.Parent.Parent.Utils.ModelUtils)
local UserInputService = game:GetService("UserInputService")
local faceAnimatorService = game:FindService("FaceAnimatorService")

local CharacterUtility = require(CorePackages.Packages.Thumbnailing).CharacterUtility
local CFrameUtility = require(CorePackages.Packages.Thumbnailing).CFrameUtility

local playerViewRemoteEventSupport = game:GetEngineFeature("PlayerViewRemoteEventSupport")

local trackerStreamAnimation
local v
local defineFastFlag = game:DefineFastFlag("SelfViewRestorePoseSynchronization", false)
local defineFastFlag2 = game:DefineFastFlag("DebugSelfViewPerfBenchmark", false)
local GetFFlagSelfViewVisibilityFix = require(CorePackages.Workspace.Packages.SharedFlags).GetFFlagSelfViewVisibilityFix

local RunService = game:GetService("RunService")

local y = 1.31

local v2 = 0

local connection
local characterAddedConnection
local connections = {}

local v3 = {}

local animator
local tracksByAnimationId = {}
local playingAnimationTracksByAnimationId = {}
local color
local size

local viewportFrame
local camera

local vector3 = Vector3.new(1.1721, 1.1811, 1.1578)
local currentWorldModel
local selfAvatar
local head
local part
local neck
local cframe
local instance
local ancestorName
local guiObject
local characterAdded2 = false

local count = 0

local connections2 = ({})
local config = {
	AnimationPlayed = "AnimationPlayed",
	AnimationPlayedCoreScript = "AnimationPlayedCoreScript",
	DescendantAdded = "DescendantAdded",
	DescendantRemoving = "DescendantRemoving",
	HeadSize = "HeadSize",
	Color = "Color",
	CharacterAdded = "CharacterAdded",
	CharacterRemoving = "CharacterRemoving",
	HumanoidStateChanged = "HumanoidStateChanged",
	FaceControlsChanged = "FaceControlsChanged",
}

local Players = game:GetService("Players")
if not Players.LocalPlayer then
	warn("Players.LocalPlayer does not exist")
end
local LocalPlayer = Players.LocalPlayer

local flag = false

function setCloneDirty(cloneDirty: boolean)
	if cloneDirty then
		v2 = 0.35
	else
		v2 = 0
	end
end

function createCloneAnchor()
	if currentWorldModel ~= nil then
		currentWorldModel:Destroy()
		currentWorldModel = nil
	end

	local worldModel = Instance.new("WorldModel")
	worldModel.Parent = viewportFrame

	currentWorldModel = worldModel
end

local function clearObserver(key: string) -- 19 equivalent calls inferred from this helper
	if connections2[key] then
		connections2[key]:Disconnect()
		connections2[key] = nil
	end
end

function clearCloneCharacter()
	if selfAvatar then
		selfAvatar:Destroy()
		selfAvatar = nil
	end

	if not currentWorldModel then
		warn("cloneAnchor is nil, this shouldn't be possible")
		return
	end
	assert(currentWorldModel ~= nil)
	local selfAvatar2 = currentWorldModel:FindFirstChild("SelfAvatar")
	if selfAvatar2 then
		selfAvatar2:Destroy()
	end

	createCloneAnchor()
end

local function clearClone()
	stopRenderStepped()
	clearObserver("AnimationPlayed") -- inferred equivalent call
	clearObserver("AnimationPlayedCoreScript") -- inferred equivalent call
	for _, track in tracksByAnimationId do
		if track then
			track:Stop(0)
		end
	end
	if v then
		v:Stop(0)
		v = nil
	end

	animator = nil
	tracksByAnimationId = {}

	clearCloneCharacter()
end

local function syncTrack(animator, data)
	if not animator or not data.Animation then
		return
	end

	local v4
	if not data.Animation or not data.Animation:IsA("Animation") then
		if data.Animation and data.Animation:IsA("TrackerStreamAnimation") then
			if v then
				v:Stop(0)
			end
			trackerStreamAnimation = Instance.new("TrackerStreamAnimation")
			assert(trackerStreamAnimation ~= nil)
			if game:GetEngineFeature("UseNewLoadStreamAnimationAPI") then
				v = animator:LoadStreamAnimationV2(trackerStreamAnimation, LocalPlayer, false, false)
			else
				v = animator:LoadStreamAnimationForSelfieView_deprecated(trackerStreamAnimation, LocalPlayer)
			end
			v4 = v
		else
			warn("No animation to clone in SelfView")
		end
	end

	if v4 then
		v4:Play()
		v4.Priority = data.Priority

		connections[data] = data.Stopped:Connect(function()
			v4:Stop(0)
			if connections[data] then
				connections[data]:Disconnect()
			end
		end)
	end
end

local function updateClone(player) -- 1 equivalent call inferred from this helper
	clearClone()

	if not player then
		return
	end
	assert(player ~= nil)

	startRenderStepped(player)

	local _character = player.Character

	if not player or not player.Character then
		return
	end

	local character = player.Character

	if not character then
		return
	end

	assert(character ~= nil)

	local animator2 = ModelUtils.getAnimator(character, 10)

	clearCloneCharacter()

	local archivable = character.Archivable
	character.Archivable = true

	local head = ModelUtils.getHead(character)

	if not head then
		return
	end

	selfAvatar = character:Clone()
	if selfAvatar == nil then
		return
	end
	assert(selfAvatar ~= nil)

	ModelUtils.resetPartOrientation(selfAvatar)

	ModelUtils.updateTransparency(selfAvatar, v3)

	ModelUtils.removeTags(selfAvatar)

	selfAvatar.Name = "SelfAvatar"

	ModelUtils.removeScripts(selfAvatar)

	ModelUtils.sanitizeCharacter(selfAvatar)

	character.Archivable = archivable

	selfAvatar.Parent = currentWorldModel

	local humanoidRootPart = selfAvatar:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart then
		humanoidRootPart.CFrame = CFrame.new(Vector3.zero)
		assert(camera ~= nil)

		if head then
			local head2 = ModelUtils.getHead(selfAvatar)
			if head2 then
				assert(head2 ~= nil)

				local targetCFrame = CFrameUtility.CalculateTargetCFrame(head2.CFrame)
				local headExtents, vector = CharacterUtility.CalculateHeadExtents(selfAvatar, targetCFrame)

				local vector3_2 = Vector3.new(headExtents.X, headExtents.Y, headExtents.Z)
				local vector3_3 = Vector3.new(vector.X, vector.Y, vector.Z)
				vector3 = vector3_3 - vector3_2

				assert(vector3 ~= nil)

				y = head2.Size.Y
				local _ = math.min(vector3.X, vector3.Y)
				local min = math.min(vector3.X, vector3.Z)

				local model = Instance.new("Model")
				model.Parent = selfAvatar
				local head3 = ModelUtils.getHead(selfAvatar)
				character.Archivable = true
				part = head3:Clone()

				assert(part ~= nil)
				part.CanCollide = false
				part.Parent = model

				neck = ModelUtils.getNeck(selfAvatar, part)

				cframe = part.CFrame
				part:Destroy()
				assert(cframe ~= nil)

				local position = cframe.Position + cframe.LookVector * (min * 2)
				camera.CFrame = CFrame.lookAt(position + Vector3.new(0, 0.105, -0.25), cframe.Position)
				camera.Focus = cframe

				character.Archivable = archivable
				model:Destroy()
			end
		else
			local position = humanoidRootPart.Position + humanoidRootPart.CFrame.LookVector * 2.5
			camera.CFrame = CFrame.lookAt(position + Vector3.new(0, 1.5, 0), humanoidRootPart.Position)
			camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.Angles(-0.0006981317007977319, math.pi, 0)
		end
	end

	if selfAvatar == nil then
		return
	end

	local humanoid = selfAvatar:FindFirstChildWhichIsA("Humanoid")
	if humanoid then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end
	animator = ModelUtils.getAnimator(selfAvatar, 0)

	if animator then
		if not defineFastFlag then
			local playingAnimationTracks = animator:GetPlayingAnimationTracks()
			local playingAnimationTracksCoreScript = animator:GetPlayingAnimationTracksCoreScript()

			for _, playingAnimationTrack in ipairs(playingAnimationTracks) do
				if playingAnimationTrack ~= nil then
					playingAnimationTrack:Stop(0)
					playingAnimationTrack:Destroy()
				end
			end

			for _, instance in ipairs(playingAnimationTracksCoreScript) do
				if instance ~= nil then
					instance:Stop(0)
					instance:Destroy()
				end
			end

			if trackerStreamAnimation then
				trackerStreamAnimation:Destroy()
				trackerStreamAnimation = nil
			end
		end

		if animator2 then
			if defineFastFlag then
				animator:SynchronizeWith(animator2)
			else
				for _, data in ipairs(animator2:GetPlayingAnimationTracksCoreScript()) do
					syncTrack(animator, data)
				end

				connections2.AnimationPlayedCoreScript = animator2.AnimationPlayedCoreScript:Connect(
					function(data)
						syncTrack(animator, data)
					end
				)
			end

			setCloneDirty(false)
		end
	end
end

local function hasProperty(head, key) -- 4 equivalent calls inferred from this helper
	local _ = head[key]
end

function updateCachedHeadColor(head)
	if head == nil then
		return
	end
	assert(head ~= nil)

	local success = pcall(function()
		hasProperty(head, "Color") -- inferred equivalent call
	end)

	if success then
		color = head.Color
		local success2 = pcall(function()
			hasProperty(head, "Size") -- inferred equivalent call
		end)
		if success2 then
			size = head.Size
		end
	end
end

local function addHumanoidStateChangedObserver(humanoid)
	if not humanoid then
		return
	end
	if not connections2.HumanoidStateChanged then
		connections2.HumanoidStateChanged = humanoid.StateChanged:Connect(function(oldState, newState)
			if oldState == Enum.HumanoidStateType.PlatformStanding and newState == Enum.HumanoidStateType.Running then
				setCloneDirty(true)
			end
			if newState == Enum.HumanoidStateType.GettingUp then
				setCloneDirty(true)
			end
		end)
	end
end

local function addFaceControlsObserver(p)
	if not connections2.FaceControlsChanged then
		connections2.FaceControlsChanged = p.InternalFacsOverrideChanged:Connect(function()
			setCloneDirty(true)
		end)
	end
end

local function characterAdded(character)
	if viewportFrame == nil or instance == nil then
		return
	end
	if not character then
		return
	end

	head = ModelUtils.getHead(character)
	updateCachedHeadColor(head)
	clearObserver("DescendantAdded") -- inferred equivalent call
	clearObserver("DescendantRemoving") -- inferred equivalent call
	clearObserver("HeadSize") -- inferred equivalent call
	clearObserver("Color") -- inferred equivalent call

	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if humanoid and humanoid and not connections2[config.HumanoidStateChanged] then
		connections2[config.HumanoidStateChanged] = humanoid.StateChanged:Connect(function(oldState, newState)
			if oldState == Enum.HumanoidStateType.PlatformStanding and newState == Enum.HumanoidStateType.Running then
				setCloneDirty(true)
			end
			if newState == Enum.HumanoidStateType.GettingUp then
				setCloneDirty(true)
			end
		end)
	end

	local faceControls = character:FindFirstChildWhichIsA("FaceControls", true)
	if faceControls and not connections2[config.FaceControlsChanged] then
		connections2[config.FaceControlsChanged] = faceControls.InternalFacsOverrideChanged:Connect(function()
			setCloneDirty(true)
		end)
	end

	connections2.DescendantAdded = character.DescendantAdded:Connect(function(descendant)
		if viewportFrame == nil or instance == nil then
			return
		end
		if descendant.Name == "Head" then
			head = ModelUtils.getHead(character)

			updateCachedHeadColor(head)
		end

		if descendant:IsA("Humanoid") and descendant and not connections2[config.HumanoidStateChanged] then
			connections2[config.HumanoidStateChanged] = descendant.StateChanged:Connect(function(oldState, newState)
				if
					oldState == Enum.HumanoidStateType.PlatformStanding
					and newState == Enum.HumanoidStateType.Running
				then
					setCloneDirty(true)
				end
				if newState == Enum.HumanoidStateType.GettingUp then
					setCloneDirty(true)
				end
			end)
		end

		if descendant:IsA("FaceControls") and not connections2[config.FaceControlsChanged] then
			connections2[config.FaceControlsChanged] = descendant.InternalFacsOverrideChanged:Connect(function()
				setCloneDirty(true)
			end)
		end

		if ModelUtils.shouldMarkCloneDirtyForDescendant(descendant) then
			setCloneDirty(true)
		end
	end)
	connections2.DescendantRemoving = character.DescendantRemoving:Connect(function(descendant)
		if viewportFrame == nil or instance == nil then
			return
		end

		if descendant and (descendant:IsA("MeshPart") or descendant:IsA("Accessory")) then
			if descendant:IsA("MeshPart") and descendant.MeshId == "" then
				return
			end

			if ModelUtils.shouldMarkCloneDirtyForDescendant(descendant) then
				setCloneDirty(true)
			end
		end
	end)

	setCloneDirty(true)
	characterAdded2 = true
end

local function createViewport()
	if viewportFrame then
		viewportFrame:Destroy()
	end

	viewportFrame = Instance.new("ViewportFrame")
	viewportFrame.Position = UDim2.new(0, 0, 0, 0)
	viewportFrame.Size = UDim2.new(1, 0, 1, 0)
	viewportFrame.BackgroundTransparency = 1
	viewportFrame.Parent = instance

	viewportFrame.Ambient = Color3.new(0.7529411765, 0.7098039216, 0.7137254902)
	viewportFrame.LightColor = Color3.new(1, 0.9960784314, 0.9960784314)
	viewportFrame.LightDirection = Vector3.new(9.5, -12, 7.5)
	viewportFrame.IsMirrored = true

	local _uiCorner = Instance.new("UICorner")
	local uiCorner = Instance.new("UICorner")
	uiCorner.Parent = viewportFrame

	createCloneAnchor()

	if instance then
		instance.Destroying:Connect(clearViewportFrame)
	end

	camera = Instance.new("Camera")
	assert(camera ~= nil)

	camera.FieldOfView = 70
	viewportFrame.CurrentCamera = camera
	camera.Parent = viewportFrame
end

function ReInit(player)
	assert(player.Character ~= nil)

	if GetFFlagSelfViewVisibilityFix() and guiObject and not guiObject.Visible then
		flag = false
		return
	end

	head = ModelUtils.getHead(player.Character)
	updateCachedHeadColor(head)

	setCloneDirty(false)
	clearObserver("CharacterAdded") -- inferred equivalent call
	clearObserver("CharacterRemoving") -- inferred equivalent call
	clearClone()
	createViewport()
	playerAdded(player)
	startRenderStepped(player)
end

local function onCharacterAdded(character)
	if characterAddedConnection then
		characterAddedConnection:Disconnect()
	end
	if characterAdded2 then
		ReInit(LocalPlayer)
	else
		characterAdded(character)
	end

	clearObserver("HumanoidStateChanged") -- inferred equivalent call

	local humanoid = character:FindFirstChildWhichIsA("Humanoid")
	if humanoid then
		if not humanoid then
			return
		end
		if not connections2[config.HumanoidStateChanged] then
			connections2[config.HumanoidStateChanged] = humanoid.StateChanged:Connect(function(oldState, newState)
				if
					oldState == Enum.HumanoidStateType.PlatformStanding
					and newState == Enum.HumanoidStateType.Running
				then
					setCloneDirty(true)
				end
				if newState == Enum.HumanoidStateType.GettingUp then
					setCloneDirty(true)
				end
			end)
		end
	end
end

local function FindInParents(ancestorName: string?): Instance? -- 1 equivalent call inferred from this helper
	if not ancestorName then
		return nil
	end

	if not instance then
		return nil
	end

	assert(instance ~= nil, "Wrapper Frame cannot be nil")
	assert(ancestorName ~= nil, "Frame name cannot be nil ")

	return instance:FindFirstAncestor(ancestorName)
end

function clearViewportFrame()
	if viewportFrame then
		viewportFrame:Destroy()
	end
	instance = nil
	stopRenderStepped()
end

local function onOuterContainerVisibilityChanged()
	if guiObject then
		if guiObject.Visible then
			if not characterAdded2 then
				return
			end
			flag = true
		else
			flag = false
		end
	end
end

function playerAdded(player)
	if player ~= nil and player == LocalPlayer then
		if characterAddedConnection ~= nil then
			characterAddedConnection:Disconnect()
			characterAddedConnection = nil
			clearObserver("CharacterAdded") -- inferred equivalent call
		end

		local _character = player.Character
		local character = player.Character

		characterAddedConnection = player.CharacterAdded:Connect(onCharacterAdded)

		if character then
			characterAdded(character)
		end

		connections2.CharacterAdded = player.CharacterAdded:Connect(characterAdded)
		connections2.CharacterRemoving = player.CharacterRemoving:Connect(function()
			clearObserver("DescendantAdded") -- inferred equivalent call
			clearObserver("DescendantRemoving") -- inferred equivalent call
			clearObserver("HeadSize") -- inferred equivalent call
			clearObserver("Color") -- inferred equivalent call
			updateClone() -- inferred equivalent call
			clearObserver("CharacterRemoving") -- inferred equivalent call
		end)
	end
end

function stopRenderStepped()
	if connection then
		connection:Disconnect()
		connection = nil
	end
end

function updateClonePartsColor(color2)
	local success = pcall(function()
		hasProperty(head, "Color") -- inferred equivalent call
	end)

	if success and head and head.Color ~= color then
		local character = LocalPlayer.Character

		if not character then
			return
		end
		assert(character ~= nil)

		if not selfAvatar then
			return
		end
		assert(selfAvatar ~= nil)

		for _, part in pairs(character:GetChildren()) do
			if part:IsA("MeshPart") then
				local selfAvatarPart = selfAvatar:FindFirstChild(part.Name)
				if selfAvatarPart and selfAvatarPart:IsA("MeshPart") and selfAvatarPart.Color and part.Color then
					selfAvatarPart.Color = part.Color
				end
			end
		end
	end

	color = color2
end

function startRenderStepped(player)
	stopRenderStepped()

	local v = if defineFastFlag2 then RunService.Heartbeat else RunService.RenderStepped

	connection = v:Connect(function(p: number)
		if defineFastFlag2 then
			debug.profilebegin("faceclone")
		end

		if GetFFlagSelfViewVisibilityFix() and selfAvatar and guiObject and not flag then
			if animator ~= nil then
				local playingAnimationTracks = animator:GetPlayingAnimationTracks()
				for _, playingAnimationTrack in pairs(playingAnimationTracks) do
					if playingAnimationTrack ~= nil then
						playingAnimationTrack:Stop(0)
					end
				end
			end
			return
		end

		if LocalPlayer then
			local character = LocalPlayer.Character

			if not character or character.Parent == nil then
				return
			end
			assert(character ~= nil)

			if head == nil or head.Parent ~= character then
				head = ModelUtils.getHead(character)
			end

			if head then
				local animator2 = ModelUtils.getAnimator(character, 0)

				if animator ~= nil and animator2 ~= nil then
					assert(animator ~= nil)

					local playingAnimationTracks = animator:GetPlayingAnimationTracks()
					for _, playingAnimationTrack in pairs(playingAnimationTracks) do
						if playingAnimationTrack ~= nil then
							playingAnimationTrack:Stop(0)
						end
					end

					local playingAnimationTracks2 = animator2:GetPlayingAnimationTracks()

					playingAnimationTracksByAnimationId = {}
					for _, playingAnimationTrack in ipairs(playingAnimationTracks2) do
						local animation = playingAnimationTrack.Animation
						if animation and animation:IsA("Animation") and animation.AnimationId ~= "" then
							playingAnimationTracksByAnimationId[animation.AnimationId] = playingAnimationTrack
							if not tracksByAnimationId[animation.AnimationId] then
								tracksByAnimationId[animation.AnimationId] = animator:LoadAnimation(animation)
							end
							local track = tracksByAnimationId[animation.AnimationId]
							assert(track ~= nil)
							track:Play()
							track.TimePosition = playingAnimationTrack.TimePosition
							track.Priority = playingAnimationTrack.Priority
							track:AdjustWeight(playingAnimationTrack.WeightCurrent, 0.1)
						end
					end

					for k in tracksByAnimationId do
						local track = tracksByAnimationId[k]
						if track then
							local animation = track.Animation
							if animation and not playingAnimationTracksByAnimationId[animation.AnimationId] then
								local track2 = tracksByAnimationId[animation.AnimationId]
								if track2 ~= nil then
									track2:Stop(0)
								end
								tracksByAnimationId[animation.AnimationId] = nil
							end
						end
					end

					for _, v in ipairs(animator2:GetPlayingAnimationTracksCoreScript()) do
						local playingAnimationTracksCoreScript = animator:GetPlayingAnimationTracksCoreScript()
						for _, track in pairs(playingAnimationTracksCoreScript) do
							if track.Animation:IsA("TrackerStreamAnimation") then
								track.Priority = v.Priority
								track:AdjustWeight(v.WeightCurrent, 0)
							end
						end
					end
				end
			end

			local cframe2

			local platform = UserInputService:GetPlatform()
			if (platform == Enum.Platform.IOS or platform == Enum.Platform.Android) and animator ~= nil then
				local playingAnimationTracksCoreScript = animator:GetPlayingAnimationTracksCoreScript()
				for _, v in pairs(playingAnimationTracksCoreScript) do
					if v.Animation:IsA("TrackerStreamAnimation") then
						local _, v4 = v:GetTrackerData()
						cframe2 = v4
					end
				end
			end

			count += 1
			if count == 1 then
				count = 0

				if selfAvatar then
					if not part then
						part = ModelUtils.getHead(selfAvatar)
						if part then
							neck = ModelUtils.getNeck(selfAvatar, part)
						end
					end
					if part then
						cframe = part.CFrame
					end
				end

				if camera and part then
					local position = part.Position
					local target = part.Position

					local _cframe = part.CFrame

					if neck then
						local part0 = neck.Part0
						local _part1 = neck.Part1
						local c0 = neck.C0
						local c1 = neck.C1
						local transform = neck.Transform

						if part0 and c0 then
							local product = part0.CFrame * c0 * transform * c1:Inverse()

							target = Vector3.new(
								product.Position.X * 0.25,
								(part.CFrame.Position.Y + product.Position.Y + product.Position.Y * 0.75) * 0.33333,
								product.Position.Z
							)

							position = Vector3.new(
								product.Position.X * 0.6,
								(part.CFrame.Position.Y + product.Position.Y + product.Position.Y * 0.75) * 0.33333,
								product.Position.Z
							)
						end
					end

					if not vector3 then
						warn("boundsSize is nil, this shouldn't be possible")
					end
					assert(vector3 ~= nil)

					if
						faceAnimatorService
						and faceAnimatorService.VideoAnimationEnabled
						and (cframe2 ~= nil or playerViewRemoteEventSupport)
					then
						if playerViewRemoteEventSupport then
							local deviceCameraCFrame = game:GetService("PlayerViewService")
								:GetDeviceCameraCFrameForSelfView()
							local position2 = deviceCameraCFrame.Position
							local rx, ry, rz = deviceCameraCFrame:ToEulerAnglesYXZ()
							local cframe3 = CFrame.fromEulerAnglesYXZ(rx, ry, rz)
							local z = 0

							if position2.Z > 0 then
								z = math.clamp(0.5 - position2.Z * 3, -0.5, 0.5)
							end

							local v = -(vector3.Z + 1)

							local vector3_2 = Vector3.new(0, 0.105, math.floor((v + z * v) * 100) / 100)

							camera.CFrame = camera.CFrame:Lerp(
								CFrame.lookAt(cframe3 * (position + vector3_2), target),
								0.5
							)
						elseif cframe2 then
							local vector3_2 = Vector3.new(0, 0.105, -(vector3.Z + 1))
							local rx, ry, rz = cframe2:ToEulerAnglesXYZ()

							local cframe3 = CFrame.Angles(
								-rx * 0.5,
								-ry * 0.5,
								-rz * 0.5
							)
							camera.CFrame = CFrame.lookAt(cframe3 * (position + vector3_2), target)
						end
					else
						local vector3_2 = Vector3.new(0, y * 0.25 - 1.25, -(vector3.Z + 1) + 0.125)

						if character then
							local characterHead = character:FindFirstChild("Head")
							if characterHead then
								local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
								if humanoidRootPart then
									local cframe3 = humanoidRootPart.CFrame:Inverse() * characterHead.CFrame

									local vector3_3 = Vector3.new(
										cframe3.Position.X * 0.15 + 0.125,
										cframe3.Position.Y,
										cframe3.Position.Z * 0.05
									)

									camera.CFrame = CFrame.lookAt(position + vector3_2 + vector3_3, target)
									camera.Focus = part.CFrame
								end
							end
						end
					end
				end
			end

			if head then
				if head.Size ~= size then
					size = head.Size
					setCloneDirty(true)
				end

				local success = pcall(function()
					hasProperty(head, "Color") -- inferred equivalent call
				end)

				if success and head.Color ~= color then
					updateClonePartsColor(head.Color)
				end
			end
		end

		if v2 > 0 then
			v2 -= p
			if v2 <= 0 then
				updateClone(player)
				v2 = 0
			end
		end

		if defineFastFlag2 then
			debug.profileend()
		end
	end)
end

local function Initialize(player, p, p2: string?)
	if p then
		instance = p
	else
		return
	end

	if GetFFlagSelfViewVisibilityFix() and p2 then
		ancestorName = p2

		guiObject = FindInParents(ancestorName) -- inferred equivalent call

		if guiObject then
			guiObject:GetPropertyChangedSignal("Visible"):Connect(onOuterContainerVisibilityChanged)
		end
	end

	createViewport()

	playerAdded(player)

	Players.PlayerAdded:Connect(playerAdded)
	Players.PlayerRemoving:Connect(function(player)
		if player == LocalPlayer then
			clearObserver("HumanoidStateChanged") -- inferred equivalent call
			clearObserver("CharacterAdded") -- inferred equivalent call
			clearObserver("CharacterRemoving") -- inferred equivalent call
			clearObserver("FaceControlsChanged") -- inferred equivalent call
			clearClone()
		end
	end)

	startRenderStepped(player)

	return clearClone
end

return Initialize