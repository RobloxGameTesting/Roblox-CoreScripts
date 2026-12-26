local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local React = require(parent.React)
local AvatarModelPrefetch = require(EditProfileBackground.Common.AvatarModelPrefetch)
local AvatarScene = require(EditProfileBackground.Common.AvatarScene)
local StandInAvatar = require(EditProfileBackground.Common.StandInAvatar)
local useStandInSwap = require(script.Parent.useStandInSwap)

local FFlagProfileAvatarStandInBodyShape = require(parent.SharedFlags).FFlagProfileAvatarStandInBodyShape

local function getStandInClone(bodyShapeUserId: number?) -- 1 equivalent call inferred from this helper
	if not FFlagProfileAvatarStandInBodyShape or bodyShapeUserId == nil then
		return StandInAvatar.get()
	end
	return AvatarModelPrefetch.getBodyShapeStandIn(bodyShapeUserId):andThen(function(instance)
		return if instance then instance:Clone() else nil
	end)
end

local function StandInScene(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)

	React.useEffect(function()
		if ref.current and ref3.current then
			ref.current.CurrentCamera = ref3.current
		end

		local flag = false
		local instance
		getStandInClone(props.bodyShapeUserId):andThen(function(instance2) -- inferred equivalent call
			if instance2 == nil then
				if props.onMissing then
					props.onMissing()
				end
				return
			end
			if flag or ref2.current == nil then
				instance2:Destroy()
				return
			end
			instance = instance2
			instance2.Parent = ref2.current
			AvatarScene.place(instance2, ref3.current, props.cameraDistanceScale)
			if props.shouldAnimate then
				AvatarScene.playIdle(instance2)
			end
			if props.onPlaced then
				props.onPlaced()
			end
		end)
			:catch(function()
				if props.onMissing then
					props.onMissing()
				end
			end)

		return function()
			flag = true
			if instance then
				instance:Destroy()
			end
		end
	end, { props.bodyShapeUserId, props.cameraDistanceScale, props.shouldAnimate })

	return React.createElement("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		ref = ref,
		ImageTransparency = props.transparency,
		Ambient = props.ambient,
		LightColor = props.lightColor,
		BackgroundTransparency = 1,
	}, {
		WorldModel = React.createElement("WorldModel", { ref = ref2 }),
		Camera = React.createElement("Camera", {
			CameraType = Enum.CameraType.Scriptable,
			CFrame = props.cameraCFrame,
			ref = ref3,
		}),
	})
end

local function AvatarStandIn(props)
	local userId = if FFlagProfileAvatarStandInBodyShape then props.userId else nil

	local standInSwap
	if FFlagProfileAvatarStandInBodyShape then
		standInSwap = useStandInSwap({
			userId = userId,
			transparency = props.transparency,
			isReducedMotion = props.isReducedMotion,
			runService = props.runService,
		})
	end

	return React.createElement(React.Fragment, nil, {
		Generic = React.createElement(StandInScene, {
			transparency =
				if FFlagProfileAvatarStandInBodyShape then standInSwap.genericTransparency else props.transparency,
			cameraCFrame = props.cameraCFrame,
			ambient = props.ambient,
			lightColor = props.lightColor,
			cameraDistanceScale = props.cameraDistanceScale,
			shouldAnimate = props.shouldAnimate,
		}),
		BodyShape = if FFlagProfileAvatarStandInBodyShape and userId
			then React.createElement(StandInScene, {
				transparency = standInSwap.bodyShapeTransparency,
				cameraCFrame = props.cameraCFrame,
				ambient = props.ambient,
				lightColor = props.lightColor,
				cameraDistanceScale = props.cameraDistanceScale,
				shouldAnimate = props.shouldAnimate,
				bodyShapeUserId = userId,
				onPlaced = standInSwap.onBodyShapePlaced,
				onMissing = standInSwap.onBodyShapeMissing,
			})
			else nil,
	})
end

return AvatarStandIn