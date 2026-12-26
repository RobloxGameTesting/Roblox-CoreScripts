local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local View = Foundation.View
local Image = Foundation.Image
local useLocalUserId = require(parent.RobloxAppHooks).useLocalUserId
local useSelectedTheme = require(parent.RoactUtils).Hooks.useSelectedTheme
local getDisplayBackgroundId = require(EditProfileBackground.Common.BackgroundUtils).getDisplayBackgroundId
local Analytics = require(EditProfileBackground.Analytics)
local ErrorTypes = Analytics.ErrorTypes

local FFlagProfilePlatformNewProfileHeader = require(parent.SharedFlags).FFlagProfilePlatformNewProfileHeader

local FFlagProfilePlatformMeTabMobileProfileHero = require(parent.SharedFlags).FFlagProfilePlatformMeTabMobileProfileHero
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Promise = require(parent.Promise)
local UIBlox = require(parent.UIBlox)
local LoadableImage = UIBlox.App.Loading.LoadableImage

local function shouldEnableAnimation(): boolean -- 3 equivalent calls inferred from this helper
	local preferredInput = UserInputService.PreferredInput
	return preferredInput ~= Enum.PreferredInput.Touch
end

local color = Color3.fromRGB(210, 210, 210)
local color2 = Color3.fromRGB(250, 250, 250)
local min = if FFlagProfilePlatformNewProfileHeader then 6.5 else nil
local max = if FFlagProfilePlatformNewProfileHeader then 8 else nil
local v = if FFlagProfilePlatformNewProfileHeader then 70 else nil
local angle = if FFlagProfilePlatformNewProfileHeader then math.rad(v / 2) else nil

local function getCameraDistanceForCharacterHeight(y: number, cameraDistanceScale: number): number -- 1 equivalent call inferred from this helper
	local value = y / (math.tan(angle) * 2) * cameraDistanceScale
	return math.clamp(
		value,
		min * cameraDistanceScale,
		max * cameraDistanceScale
	)
end

local v2 = if FFlagProfilePlatformNewProfileHeader then 2 else nil
local cframe = CFrame.new(Vector3.new(0, 1000, 0))

local FFlagPPVBackgroundUse2DAsLoadingState = require(parent.SharedFlags).FFlagPPVBackgroundUse2DAsLoadingState
local isGetThrottleFramerateEnabledAvailable = game:DefineFastFlag("PPVBackgroundUnthrottleProfileV2", false)
	and game:GetEngineFeature("IsGetThrottleFramerateEnabledAvailable")
local defineFastFlag = game:DefineFastFlag("PPVBackgroundUnthrottleRefCount", false)
local FFlagPPVEnable3DBackground = require(parent.SharedFlags).FFlagPPVEnable3DBackground
local FFlagProfileInspectAvatarSpin = require(parent.SharedFlags).FFlagProfileInspectAvatarSpin
local FFlagProfileInspectAvatarShopChip = require(parent.SharedFlags).FFlagProfileInspectAvatarShopChip
local AvatarModelPrefetch = require(EditProfileBackground.Common.AvatarModelPrefetch)
local FFlagProfileAvatarSeamlessLoad = require(parent.SharedFlags).FFlagProfileAvatarSeamlessLoad
local FFlagProfileAvatarLoadTelemetry = require(parent.SharedFlags).FFlagProfileAvatarLoadTelemetry
local FFlagProfileAvatarStandInBodyShape = require(parent.SharedFlags).FFlagProfileAvatarStandInBodyShape
local AvatarStandIn = require(script.Parent.AvatarStandIn)
local useAvatarCrossfade = require(script.Parent.useAvatarCrossfade)
local useSeamlessAvatarLoad = require(script.Parent.useSeamlessAvatarLoad)
local getCharacterAppearanceInfoAsync = require(EditProfileBackground.Common.getCharacterAppearanceInfoAsync)

local InsertService = game:GetService("InsertService")

local count = 0
local throttleFramerateEnabled

local function acquireUnthrottle() -- 1 equivalent call inferred from this helper
	if count == 0 then
		throttleFramerateEnabled = RunService:getThrottleFramerateEnabled()
		RunService:setThrottleFramerateEnabled(false)
	end
	count += 1
end

local function releaseUnthrottle()
	count -= 1
	if count <= 0 then
		count = 0
		RunService:setThrottleFramerateEnabled(throttleFramerateEnabled == true)
		throttleFramerateEnabled = nil
	end
end

local function playToolAnimation(instance)
	if not instance:IsDescendantOf(game) then
		return
	end

	local animate = instance:FindFirstChild("Animate")
	assert(animate ~= nil, "Expected animate to always exist")

	local toolnone = animate:FindFirstChild("toolnone")
	assert(toolnone ~= nil, "Expected tool animation to always exist")

	local animation = toolnone:GetChildren()[1]
	if animation == nil then
		return
	end
	assert(animation:IsA("Animation"), "Unexpected type for tool animation")

	local humanoid = instance:FindFirstChild("Humanoid")
	assert(humanoid ~= nil, "Expected humanoid to always exist")

	local animator = humanoid:FindFirstChild("Animator")
	assert(animator ~= nil, "Expected Animator to always exist")

	assert(animator:IsA("Animator"), "Animator should be of type Animator")

	local track = animator:LoadAnimation(animation)
	track.Looped = true
	track:Play()
end

local function BackgroundDisplay(props)
	local localUserId = useLocalUserId()
	local userId = props.userId or localUserId and tonumber(localUserId)
	local selectedTheme = useSelectedTheme()
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local state, setState = React.useState(true)

	local ref5 = if isGetThrottleFramerateEnabledAvailable then React.useRef(nil) else nil

	if FFlagPPVEnable3DBackground then
		React.useEffect(function()
			task.defer(
				function()
					if not props.currentBackgroundId then
						return
					end

					local success, result = pcall(function()
						return InsertService:LoadAsset(getDisplayBackgroundId(props.currentBackgroundId, selectedTheme))
					end)

					if success and result then
						if ref2.current then
							for _, child in pairs(ref2.current:GetChildren()) do
								if child.Name ~= "Character" then
									child:Destroy()
								end
							end
						end

						local backgroundModel = Instance.new("Model")
						backgroundModel.Name = "BackgroundModel"
						backgroundModel.Parent = ref2.current

						for _, child in pairs(result:GetChildren()) do
							child.Parent = backgroundModel
						end

						backgroundModel:PivotTo(CFrame.new(0, 7, -4.5))
						result:Destroy()

						local current = ref.current
						if current then
							current.Ambient = color
							current.LightColor = color2
							current.LightDirection = Vector3.new(-0.5, 0.2, 0.2)
						end
					end
				end
			)
		end, { props.currentBackgroundId })
	end

	if isGetThrottleFramerateEnabledAvailable then
		React.useEffect(function()
			if defineFastFlag then
				acquireUnthrottle() -- inferred equivalent call
				return releaseUnthrottle
			end

			ref5.current = RunService:getThrottleFramerateEnabled()
			RunService:setThrottleFramerateEnabled(false)
			return function()
				RunService:setThrottleFramerateEnabled(ref5.current or true)
			end
		end, {})
	end

	local equipGearR15 = React.useCallback(function(parent, parent2)
		if not parent or not parent2 then
			return
		end

		local rightHand = parent:FindFirstChild("RightHand")
		if not rightHand or not rightHand:IsA("BasePart") then
			return
		end
		local rightGripAttachment = rightHand:FindFirstChild("RightGripAttachment")
		if not rightGripAttachment or not rightGripAttachment:IsA("Attachment") then
			return
		end

		local handle = parent2:FindFirstChild("Handle")
		if not handle or not handle:IsA("BasePart") then
			return
		end

		for _, Script in ipairs(parent2:GetDescendants()) do
			if Script:IsA("Script") or Script:IsA("LocalScript") then
				Script.Disabled = true
			end
		end
		parent2.Parent = parent

		playToolAnimation(parent)

		handle.CFrame = rightGripAttachment.WorldCFrame
		local weld = Instance.new("Weld")
		weld.Parent = parent2
		weld.Part0 = handle
		weld.Part1 = rightHand
		weld.C0 = parent2.Grip
		weld.C1 = rightGripAttachment.CFrame
	end, {})

	local equipGearR6 = React.useCallback(function(parent, parent2)
		if not parent or not parent2 then
			return
		end
		local rightArm = parent:FindFirstChild("Right Arm")
		if not rightArm or not rightArm:IsA("BasePart") then
			return
		end
		local rightGripAttachment = rightArm:FindFirstChild("RightGripAttachment")
		if not rightGripAttachment or not rightGripAttachment:IsA("Attachment") then
			return
		end
		local rightShoulder = parent:FindFirstChild("Right Shoulder", true)
		if not rightShoulder or not rightShoulder:IsA("Motor6D") then
			return
		end
		local handle = parent2:FindFirstChild("Handle")
		if not handle or not handle:IsA("BasePart") then
			return
		end
		for _, Script in ipairs(parent2:GetDescendants()) do
			if Script:IsA("Script") or Script:IsA("LocalScript") then
				Script.Disabled = true
			end
		end
		parent2.Parent = parent
		rightShoulder.C0 *= CFrame.Angles(0, 0, math.rad(90))
		handle.CFrame = rightGripAttachment.WorldCFrame
		local cframe = CFrame.new(0, -1, 0) * CFrame.Angles(math.rad(-90), 0, 0)
		local weld = Instance.new("Weld")
		weld.Parent = parent2
		weld.Part0 = handle
		weld.Part1 = rightArm
		weld.C0 = parent2.Grip
		weld.C1 = cframe
	end, {})

	React.useEffect(function()
		if FFlagProfileAvatarSeamlessLoad then
			return nil
		end
		local flag = false
		task.defer(
			function()
				if not userId then
					return
				end

				local now = if FFlagProfileAvatarLoadTelemetry then os.clock() else 0
				setState(true)
				local promise = Promise.resolve(nil)
				local promise2 = Promise.resolve(nil)

				local result = AvatarModelPrefetch.get(userId)

				local promise3 = Promise.new(function(resolve)
					local success, result = pcall(function()
						if FFlagProfileInspectAvatarSpin or FFlagProfileInspectAvatarShopChip then
							return getCharacterAppearanceInfoAsync(userId)
						end
						return game:GetService("Players"):GetCharacterAppearanceInfoAsync(userId)
					end)
					if success and result then
						if result.emotes and #result.emotes > 0 then
							promise = Promise.new(function(resolve)
								local success, result2 = pcall(function()
									return (InsertService:LoadAsset(result.emotes[1].assetId)
										:FindFirstChildOfClass("Animation"))
								end)
								resolve(if success then result2 else nil)
							end)
						end

						if result.assets then
							local key = Cryo.List.findWhere(result.assets, function(asset)
								return asset.assetType.name == "Gear"
							end)
							if key then
								local asset = result.assets[key]
								promise2 = Promise.new(function(resolve)
									local success, result = pcall(function()
										return InsertService:LoadAsset(asset.id):FindFirstChildOfClass("Tool")
									end)
									resolve(
										if success and result and result:IsA("Tool") then result else nil
									)
								end)
							end
						end
					end
					resolve(if success then result else nil)
				end)

				local success, characters = Promise.all({
					result,
					promise3:catch(function()
						return nil
					end),
				}):await()

				if not success then
					if props.analytics then
						props.analytics.fireAnalyticsEvent("EditProfileBackgroundFailure", {
							errorType = ErrorTypes.CharacterModelCreationFailed,
						})
					end
					setState(false)

					if FFlagProfileAvatarLoadTelemetry and not flag and props.onAvatarLoadFinished and ref2.current then
						props.onAvatarLoadFinished({
							succeeded = false,
							loadTimeMs = (os.clock() - now) * 1000,
						})
					end
					return
				end

				local character = characters[1]
				local character2 = characters[2]
				AvatarModelPrefetch.clear(userId)

				character.Name = "Character"
				character.Parent = ref2.current

				if character.PrimaryPart then
					character.PrimaryPart.CFrame = cframe
				end

				ref4.current = character

				if character2 then
					local _, v = promise2:await()
					if v then
						local playerAvatarType = character2.playerAvatarType
						if playerAvatarType == "R15" then
							equipGearR15(character, v)
						elseif playerAvatarType == "R6" then
							equipGearR6(character, v)
						end
					end
				end

				local humanoid = character:FindFirstChild("Humanoid")
				if humanoid then
					Promise.race({
						Promise.fromEvent(humanoid.ClusterCompositionFinished),
						Promise.delay(3),
					}):await()
				end

				if character.PrimaryPart then
					character.PrimaryPart.CFrame = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -10))
					local rightFoot = character:FindFirstChild("RightFoot") or character:FindFirstChild("Right Leg")
					if rightFoot and rightFoot:IsA("BasePart") then
						local y = rightFoot.Position.Y - rightFoot.Size.Y / 2

						local y2 = character.PrimaryPart.Position.Y
						local y3 = y2 + (-3 - y)

						character.PrimaryPart.CFrame = CFrame.lookAt(
							Vector3.new(0, y3, 0),
							Vector3.new(0, 0, -10)
						)

						if FFlagProfilePlatformNewProfileHeader and ref3.current then
							local cframe2, size = character:GetBoundingBox()
							local y4 = size.Y + v2
							local y5 = cframe2.Position.Y

							local v
							if FFlagProfilePlatformMeTabMobileProfileHero then
								v = getCameraDistanceForCharacterHeight(y4, props.cameraDistanceScale or 1) -- inferred equivalent call
							else
								v = math.clamp(
									y4 / (math.tan(angle) * 2),
									min,
									max
								)
							end

							local vector3 = Vector3.new(0, 0, -v)
							local vector3_2 = Vector3.new(0, y5, 10)
							ref3.current.CFrame = CFrame.lookAt(vector3, vector3_2)
						end
					end
				end
				setState(false)

				if FFlagProfileAvatarLoadTelemetry and not flag and props.onAvatarLoadFinished and ref2.current then
					props.onAvatarLoadFinished({
						succeeded = true,
						loadTimeMs = (os.clock() - now) * 1000,
					})
				end
				if FFlagProfileInspectAvatarSpin or FFlagProfileInspectAvatarShopChip then
					local onSceneReady = props.onSceneReady
					if onSceneReady and ref3.current and ref.current and ref2.current then
						onSceneReady({
							character = character,
							camera = ref3.current,
							viewportFrame = ref.current,
							worldModel = ref2.current,
						})
					end
				end
				if isGetThrottleFramerateEnabledAvailable or shouldEnableAnimation() then -- inferred equivalent call
					local success2 = pcall(function()
						local _, animation = promise:await()

						local animation1 = character:FindFirstChild("Animate")
							:FindFirstChild("idle")
							:FindFirstChild("Animation1")
						local animator = character:FindFirstChild("Humanoid"):FindFirstChild("Animator")

						if animation1 and animator and animator:IsA("Animator") then
							local track = animator:LoadAnimation(animation1)
							if animation then
								local animatorTrack = animator:LoadAnimation(animation)
								animatorTrack.Looped = false
								animatorTrack:Play()
								animatorTrack.Stopped:Connect(function()
									track:Play()
								end)
							else
								track:Play()
							end
						end
					end)

					if not success2 and props.analytics then
						props.analytics.fireAnalyticsEvent("EditProfileBackgroundFailure", {
							errorType = ErrorTypes.CharacterAnimationFailed,
						})
					end
				end
			end
		)

		if FFlagProfileAvatarLoadTelemetry then
			return function()
				flag = true
			end
		end
		return nil
	end, { userId, if FFlagProfilePlatformMeTabMobileProfileHero then props.cameraDistanceScale else nil })

	local seamlessAvatarLoad
	if FFlagProfileAvatarSeamlessLoad then
		seamlessAvatarLoad = useSeamlessAvatarLoad({
			userId = userId,
			localUserId = localUserId,
			cameraDistanceScale = props.cameraDistanceScale,
			shouldAnimate = isGetThrottleFramerateEnabledAvailable or shouldEnableAnimation(), -- inferred equivalent call
			analytics = props.analytics,
			onSceneReady = props.onSceneReady,
			onAvatarLoadFinished = props.onAvatarLoadFinished,
			viewportFrameRef = ref,
			worldModelRef = ref2,
			cameraRef = ref3,
			characterRef = ref4,
			equipGearR15 = equipGearR15,
			equipGearR6 = equipGearR6,
		})
	end

	local hasFailed = if FFlagProfileAvatarSeamlessLoad then seamlessAvatarLoad.hasFailed else false

	local reducedMotion
	if FFlagProfileAvatarSeamlessLoad then
		reducedMotion = Foundation.Hooks.usePreferences().reducedMotion == true
	else
		reducedMotion = false
	end

	local avatarCrossfade
	if FFlagProfileAvatarSeamlessLoad then
		avatarCrossfade = useAvatarCrossfade({
			isRevealed = not seamlessAvatarLoad.isLoading,
			isReducedMotion = reducedMotion,
		})
	end

	React.useEffect(function()
		if ref.current and ref3.current then
			ref.current.CurrentCamera = ref3.current
		end
	end)

	return React.createElement(View, {
		Size = UDim2.new(1, 0, 0, props.height),
		ZIndex = 2,
	}, {
		Background = React.createElement("ViewportFrame", {
			Size = UDim2.fromScale(1, 1),
			ref = ref,
			Ambient = color,
			LightColor = color2,
			BackgroundTransparency = 1,

			ImageTransparency = if FFlagProfileAvatarSeamlessLoad then avatarCrossfade.avatarTransparency else nil,
		}, {
			WorldModel = React.createElement("WorldModel", { ref = ref2 }),
			Camera = React.createElement("Camera", {
				CameraType = Enum.CameraType.Scriptable,
				CFrame = CFrame.lookAt(Vector3.new(0, 0, -8), Vector3.new(0, 1, 10)),
				ref = ref3,
			}),
		}),
		StandIn = if FFlagProfileAvatarSeamlessLoad and avatarCrossfade.isStandInShown and not hasFailed
			then React.createElement(
				View,
				{ tag = "size-full-full", ZIndex = 2 },
				{
					AvatarStandIn = React.createElement(AvatarStandIn, {
						transparency = avatarCrossfade.standInTransparency,
						cameraCFrame = CFrame.lookAt(Vector3.new(0, 0, -8), Vector3.new(0, 1, 10)),
						ambient = color,
						lightColor = color2,
						cameraDistanceScale = props.cameraDistanceScale,
						shouldAnimate = isGetThrottleFramerateEnabledAvailable or shouldEnableAnimation(), -- inferred equivalent call
						userId = if FFlagProfileAvatarStandInBodyShape then userId else nil,
						isReducedMotion = if FFlagProfileAvatarStandInBodyShape then reducedMotion else nil,
					}),
				}
			)
			else nil,

		FailedThumbnail = if FFlagProfileAvatarSeamlessLoad and hasFailed and props.userThumbnail
			then React.createElement(Image, {
				tag = "anchor-center-center",
				Position = UDim2.new(0.5, 0, 0.5, -24),
				Size = UDim2.new(1, -48, 1, -48),
				ScaleType = Enum.ScaleType.Fit,
				Image = props.userThumbnail,
				ZIndex = 2,
			})
			else nil,

		LoadingFrame = not FFlagProfileAvatarSeamlessLoad and state and React.createElement(
			View,
			{ tag = "size-full-full", ZIndex = 2 },
			{
				if FFlagPPVBackgroundUse2DAsLoadingState then React.createElement(LoadableImage, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, -24),
					Size = UDim2.new(1, -48, 1, -48),
					ScaleType = Enum.ScaleType.Fit,
					BackgroundTransparency = 1,
					Image = props.userThumbnail,
					useShimmerAnimationWhileLoading = true,
					ZIndex = 2,
				}) else React.createElement(Loading, {
					size = IconSize.Large,
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
				}),
			}
		),
	})
end

return BackgroundDisplay