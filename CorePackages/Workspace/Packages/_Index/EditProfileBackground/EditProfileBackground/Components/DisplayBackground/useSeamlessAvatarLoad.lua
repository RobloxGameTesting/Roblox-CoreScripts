local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Promise = require(parent.Promise)
local Analytics = require(EditProfileBackground.Analytics)
local ErrorTypes = Analytics.ErrorTypes
local AvatarModelPrefetch = require(EditProfileBackground.Common.AvatarModelPrefetch)
local AvatarScene = require(EditProfileBackground.Common.AvatarScene)
local getCharacterAppearanceInfoAsync = require(EditProfileBackground.Common.getCharacterAppearanceInfoAsync)

local FFlagProfileAvatarLoadTelemetry = require(parent.SharedFlags).FFlagProfileAvatarLoadTelemetry
local FFlagProfileAvatarStandInBodyShape = require(parent.SharedFlags).FFlagProfileAvatarStandInBodyShape
local FFlagProfileInspectAvatarSpin = require(parent.SharedFlags).FFlagProfileInspectAvatarSpin
local FFlagProfileInspectAvatarShopChip = require(parent.SharedFlags).FFlagProfileInspectAvatarShopChip

local InsertService = game:GetService("InsertService")

local function useSeamlessAvatarLoad(data)
	local userId = data.userId
	local localUserId = data.localUserId
	local isLoading, setIsLoading = React.useState(true)
	local hasFailed, setHasFailed = React.useState(false)

	React.useEffect(function()
		if not userId then
			return nil
		end
		local worldModelRef = data.worldModelRef
		local cameraRef = data.cameraRef
		local viewportFrameRef = data.viewportFrameRef
		local characterRef = data.characterRef
		local flag = false
		local currentCharacter
		local startTime = os.clock()
		setIsLoading(true)
		setHasFailed(false)

		local function reportLoad(succeeded: boolean, compositionTimedOut: boolean?) -- 2 equivalent calls inferred from this helper
			local onAvatarLoadFinished = data.onAvatarLoadFinished
			if FFlagProfileAvatarLoadTelemetry and onAvatarLoadFinished then
				onAvatarLoadFinished({
					succeeded = succeeded,
					loadTimeMs = (os.clock() - startTime) * 1000,
					compositionTimedOut = compositionTimedOut,
				})
			end
		end

		task.defer(function()
			if flag then
				return
			end

			local v = if FFlagProfileAvatarStandInBodyShape
				then AvatarModelPrefetch.getAppearanceInfo(userId)
				else Promise.new(function(resolve)
					local success, result = pcall(getCharacterAppearanceInfoAsync, userId)
					resolve(if success then result else nil)
				end)
			local promise = v:andThen(function(p)
				if flag or not p or not p.assets then
					return nil
				end
				local key = Cryo.List.findWhere(p.assets, function(asset)
					return asset.assetType.name == "Gear"
				end)
				if not key then
					return nil
				end
				local asset = p.assets[key]
				return Promise.new(function(resolve)
					local success, result = pcall(function()
						return InsertService:LoadAsset(asset.id):FindFirstChildOfClass("Tool")
					end)
					resolve(
						if success and result and result:IsA("Tool") then {
							tool = result,
							bodyType = p.playerAvatarType,
						} else nil
					)
				end)
			end)

			local success, instance = AvatarModelPrefetch.get(userId):await()
			if flag then
				return
			end
			if not success then
				local analytics = data.analytics
				if analytics then
					analytics.fireAnalyticsEvent("EditProfileBackgroundFailure", {
						errorType = ErrorTypes.CharacterModelCreationFailed,
					})
				end
				setHasFailed(true)
				setIsLoading(false)
				reportLoad(false) -- inferred equivalent call
				return
			end

			if localUserId and tonumber(localUserId) == userId then
				AvatarModelPrefetch.clear(userId)
			end

			local character = instance:Clone()
			currentCharacter = character
			character.Name = "Character"

			local flag2 = false
			local humanoid = character:FindFirstChildOfClass("Humanoid")

			local promise2 = if humanoid
				then Promise.race({
					Promise.fromEvent(humanoid.ClusterCompositionFinished),
					Promise.delay(3):andThen(function()
						flag2 = true
					end),
				})
				else Promise.resolve()

			character.Parent = worldModelRef.current
			characterRef.current = character
			AvatarScene.place(character, cameraRef.current, data.cameraDistanceScale)

			local function reportAnimationFailure() -- 2 equivalent calls inferred from this helper
				local analytics = data.analytics
				if analytics then
					analytics.fireAnalyticsEvent("EditProfileBackgroundFailure", {
						errorType = ErrorTypes.CharacterAnimationFailed,
					})
				end
			end

			local v2
			local v3
			if data.shouldAnimate then
				local success2, result, v4 = pcall(function()
					return AvatarScene.playIdle(character), AvatarScene.getEquippedEmoteAssetId(character)
				end)
				if success2 and result then
					v2 = result
					v3 = v4
				else
					reportAnimationFailure() -- inferred equivalent call
				end
			end

			local promise3 = if v3
				then Promise.new(function(resolve)
					local success, result = pcall(function()
						return InsertService:LoadAsset(v3):FindFirstChildOfClass("Animation")
					end)
					resolve(if success then result else nil)
				end)
				else Promise.resolve(nil)

			promise:andThen(function(p)
				if flag or not p then
					return
				end
				if p.bodyType == "R15" then
					data.equipGearR15(character, p.tool)
				elseif p.bodyType == "R6" then
					data.equipGearR6(character, p.tool)
				end
			end)

			promise2:await()
			if flag then
				return
			end
			AvatarScene.place(character, cameraRef.current, data.cameraDistanceScale)
			setIsLoading(false)
			reportLoad(true, flag2) -- inferred equivalent call

			if FFlagProfileInspectAvatarSpin or FFlagProfileInspectAvatarShopChip then
				local onSceneReady = data.onSceneReady
				if onSceneReady and cameraRef.current and viewportFrameRef.current and worldModelRef.current then
					onSceneReady({
						character = character,
						camera = cameraRef.current,
						viewportFrame = viewportFrameRef.current,
						worldModel = worldModelRef.current,
					})
				end
			end

			promise3:andThen(function(p)
				if flag or not p then
					return
				end
				if not pcall(AvatarScene.playEmote, character, p, v2) then
					reportAnimationFailure() -- inferred equivalent call
				end
			end)
		end)

		return function()
			flag = true
			if currentCharacter then
				currentCharacter:Destroy()
				if characterRef.current == currentCharacter then
					characterRef.current = nil
				end
			end
		end
	end, { userId, data.cameraDistanceScale, localUserId })

	return { isLoading = isLoading, hasFailed = hasFailed }
end

return useSeamlessAvatarLoad