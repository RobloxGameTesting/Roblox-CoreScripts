local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local EventConnection = ReactUtils.EventConnection
local Foundation = require(parent.Foundation)

local OutfitViewportUtils = require(script.Parent.OutfitViewportUtils)
local useOutfitViewportInteractions = require(script.Parent.useOutfitViewportInteractions)

local defineFastFlag = game:DefineFastFlag("AvatarSwitcherPlayRandomEmote", false)

local FFlagAvatarSwitcherAccurateAvatarWarning = require(parent.AvatarExperienceFlags).FFlagAvatarSwitcherAccurateAvatarWarning

local color = Color3.fromRGB(218, 203, 173)

local function OutfitViewport(props)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(nil)
	local state, setState = React.useState(true)
	local ref4 = React.useRef("")
	local ref5 = React.useRef(0)

	local flag = not state
	local outfitViewportInteractions = useOutfitViewportInteractions({
		defaultCameraDistanceRef = ref5,
	})

	local callback = React.useCallback(function(p: number?, p2)
		setState(true)
		if ref.current then
			ref.current:ClearAllChildren()
		end

		if not p or not p2 then
			return
		end

		local current = HttpService:GenerateGUID(false)
		ref4.current = current
		local result, rootPart

		if FFlagAvatarSwitcherAccurateAvatarWarning then
			local success, v
			success, result, v = pcall(function()
				return OutfitViewportUtils.buildOutfitModel(p, p2)
			end)
			if not success or not result or not v then
				if props.onLoadingFailed then
					props.onLoadingFailed()
				end
				return
			end

			local humanoid = result:WaitForChild("Humanoid", 10)
			rootPart = humanoid and humanoid.RootPart
			if not humanoid or not rootPart then
				if props.onLoadingFailed then
					props.onLoadingFailed()
				end
				return
			end

			if ref4.current ~= current then
				result:Destroy()
				return
			end

			if props.onLoaded then
				props.onLoaded(humanoid, v)
			end
		else
			local success, result2 = pcall(function()
				return OutfitViewportUtils.buildOutfitModel(p, p2)
			end)
			if not success or not result2 then
				if props.onLoadingFailed then
					props.onLoadingFailed()
				end
				return
			end

			result = result2
			rootPart = result:WaitForChild("HumanoidRootPart", 10)
			if not rootPart then
				if props.onLoadingFailed then
					props.onLoadingFailed()
				end
				return
			end

			if ref4.current ~= current then
				result:Destroy()
				return
			end
		end

		result.Parent = ref.current
		local boundingBox = result:GetBoundingBox()

		rootPart.CFrame = CFrame.new(rootPart.CFrame.Position - boundingBox.Position)

		ref5.current = OutfitViewportUtils.getCameraDistance(result, 50)
		if defineFastFlag then
			OutfitViewportUtils.playRandomEmote(result)
		else
			local idleAnimationForAvatar = OutfitViewportUtils.loadIdleAnimationForAvatar(result)
			if idleAnimationForAvatar then
				idleAnimationForAvatar:Play()
			end
		end

		setState(false)
	end, { props.onLoadingFailed })

	React.useEffect(function()
		task.spawn(function()
			callback(props.outfitId, props.rigType)
		end)
	end, { props.outfitId, props.rigType, callback })

	React.useLayoutEffect(function()
		if ref3.current then
			ref3.current.CurrentCamera = ref2.current
		end
	end, {})

	local callback2 = React.useCallback(function(interactable: boolean)
		local screenGui = ref3.current and ref3.current:FindFirstAncestorOfClass("ScreenGui")
		local inputWrapper = screenGui and screenGui:FindFirstChild("InputWrapper", true)
		if inputWrapper and inputWrapper:IsA("Frame") then
			inputWrapper.Interactable = interactable
		end
	end, {})

	return React.createElement("ViewportFrame", {
		Size = UDim2.fromScale(1, 1),
		LightColor = color,
		LightDirection = Vector3.new(-1, -1, 2),
		BackgroundTransparency = 1,
		ref = ref3,
		[React.Event.InputBegan] = if flag then outfitViewportInteractions.onInputBegan else nil,
		[React.Event.MouseEnter] = function()
			callback2(false)
		end,
		[React.Event.MouseLeave] = function()
			callback2(true)
		end,
	}, {
		WorldModel = React.createElement("WorldModel", { ref = ref }),

		Camera = React.createElement("Camera", {
			CameraType = Enum.CameraType.Scriptable,
			CFrame = outfitViewportInteractions.cameraCFrame,
			FieldOfView = 50,
			ref = ref2,
		}),

		LoadingSpinner = state and React.createElement(Foundation.Loading, {
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
		}),

		InputChangedConnection = flag and React.createElement(EventConnection, {
			event = UserInputService.InputChanged,
			callback = outfitViewportInteractions.onInputChanged,
		}),

		InputEndedConnection = flag and React.createElement(EventConnection, {
			event = UserInputService.InputEnded,
			callback = outfitViewportInteractions.onInputEnded,
		}),
	})
end

return React.memo(OutfitViewport)