local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")
local parent = AvatarSwitcher.Parent

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local function swipeDistanceToRotationAngle(vector3: Vector3): number -- 2 equivalent calls inferred from this helper
	return -vector3.X * 1
end

local function useOutfitViewportInteractions(p)
	local ref = React.useRef(false)
	local ref2 = React.useRef(Vector3.new())
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(0)
	local ref3 = React.useRef(0)
	local ref4 = React.useRef(0)
	local ref5 = React.useRef(nil)
	local cameraCFrame, setCameraCFrame = React.useBinding(CFrame.new())

	React.useEffect(function()
		local degrees = 0
		local name = "OutfitVewportSpin_" .. HttpService:GenerateGUID(false)
		local current = ref5.current

		RunService:BindToRenderStep(name, Enum.RenderPriority.Camera.Value + 1, function(dt: number)
			if ref.current then
				local v
				if ref5.current and current then
					v = (ref5.current - current) / dt
				else
					v = Vector2.new(0, 0)
				end
				fn(ReactOtter.instant(-v.X * 1))
			else
				degrees += dt * animatedBinding:getValue()
			end
			current = ref5.current

			local ry = math.rad(degrees) + math.rad(ref3.current) + math.rad(ref4.current)
			local cframe = CFrame.Angles(0, ry, 0)
			local current2 = p.defaultCameraDistanceRef.current

			setCameraCFrame(
				CFrame.lookAt(cframe.LookVector * current2, Vector3.zero, cframe.UpVector)
			)
		end)

		return function()
			RunService:UnbindFromRenderStep(name)
		end
	end, { fn, p.defaultCameraDistanceRef, setCameraCFrame })

	local callback = React.useCallback(function(vector3: Vector3)
		ref3.current += swipeDistanceToRotationAngle(vector3 - ref2.current) -- inferred equivalent call
		ref.current = false
		ref5.current = nil
		ref4.current = 0
		if p.onInteractionChanged then
			p.onInteractionChanged(false)
		end

		fn((ReactOtter.spring(0, { frequency = 1 })))
	end, { p.onInteractionChanged, fn })

	local onInputBegan = React.useCallback(function(_, input)
		local isMouseButton1 = input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		if isMouseButton1 and not ref.current then
			ref.current = true
			ref2.current = input.Position
			ref5.current = input.Position
			if p.onInteractionChanged then
				p.onInteractionChanged(true)
			end
		end
	end, { p.onInteractionChanged })

	local onInputChanged = React.useCallback(function(input)
		local isMouseMovement = input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch
		if ref.current and isMouseMovement then
			ref4.current = swipeDistanceToRotationAngle(input.Position - ref2.current) -- inferred equivalent call
			ref5.current = input.Position
		end
	end, {})

	local onInputEnded = React.useCallback(function(input)
		local isMouseButton1 = input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		if isMouseButton1 and ref.current then
			callback(input.Position)
		end
	end, { callback })

	return {
		onInputBegan = onInputBegan,
		onInputChanged = onInputChanged,
		onInputEnded = onInputEnded,
		cameraCFrame = cameraCFrame,
	}
end

return useOutfitViewportInteractions