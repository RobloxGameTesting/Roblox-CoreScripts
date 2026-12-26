local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local UserInputService = game:GetService("UserInputService")

local ReactUtils = require(ReactSceneUnderstanding.Parent.ReactUtils)
local React = require(ReactSceneUnderstanding.Parent.React)
local enums = require(ReactSceneUnderstanding.enums)
local useCurrentCamera = require(ReactSceneUnderstanding.useCurrentCamera)

local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState
local useEventConnection = ReactUtils.useEventConnection

local function useCameraState(p)
	local currentCamera = useCurrentCamera()
	local state, setState = useState(enums.CameraState.Idle)
	local ref = useRef(nil)

	local instance = p or currentCamera

	local callback = useCallback(function()
		setState(function(moving)
			return if moving ~= enums.CameraState.Moving then enums.CameraState.Moving else moving
		end)

		if ref.current then
			task.cancel(ref.current)
		end

		ref.current = task.delay(0.2, function()
			setState(enums.CameraState.Idle)
		end)
	end, {})

	useEventConnection(UserInputService.InputChanged, function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			callback()
		end
	end, { callback })

	useEffect(function()
		local cFrameChangedConnection = instance:GetPropertyChangedSignal("CFrame"):Connect(callback)

		return function()
			cFrameChangedConnection:Disconnect()
		end
	end, { instance, callback })

	return state
end

return useCameraState