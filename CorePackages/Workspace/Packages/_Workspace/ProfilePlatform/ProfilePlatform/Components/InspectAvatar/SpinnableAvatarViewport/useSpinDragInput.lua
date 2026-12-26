local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)

local AvatarSpin = script.Parent.Parent.AvatarSpin
local AvatarSpinPhysics = require(AvatarSpin.AvatarSpinPhysics)
local GetInspectAvatarSpinIntroStore = require(ProfilePlatform.Stores.GetInspectAvatarSpinIntroStore)

local function useSpinDragInput(data)
	local physicsRef = data.physicsRef
	local dragRef = data.dragRef
	local wasThrownRef = data.wasThrownRef
	local isClosing = data.isClosing
	local userInputService = data.userInputService
	local clock = data.clock
	local setFocusedId = data.setFocusedId
	local setShowHint = data.setShowHint

	local ref = React.useRef(data.onTap)
	ref.current = data.onTap
	local ref2 = React.useRef(data.onSpinStarted)
	ref2.current = data.onSpinStarted

	local onInputBegan = React.useCallback(function(layer, input)
		if dragRef.current or not physicsRef.current or isClosing then
			return
		end
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isTouch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		dragRef.current = {
			input = input,
			isTouch = isTouch,
			startX = input.Position.X,
			startTime = clock(),
			startPosition = Vector2.new(input.Position.X, input.Position.Y),
			layer = layer,
			isSpinning = false,
			hasMoved = false,
		}
	end, { isClosing, clock })

	React.useEffect(function()
		local function isDragInput(current, input, userInputType): boolean -- 2 equivalent calls inferred from this helper
			if current.isTouch then
				return input == current.input
			end
			return input.UserInputType == userInputType
		end

		local function letGo(current) -- 4 equivalent calls inferred from this helper
			dragRef.current = nil
			local physicsRefCurrent = physicsRef.current
			if current.isSpinning and physicsRefCurrent then
				wasThrownRef.current = true
				physicsRefCurrent:dragEnd(clock())
			end
		end

		local inputChangedConnection = userInputService.InputChanged:Connect(function(input)
			local current = dragRef.current
			local physicsRefCurrent = physicsRef.current
			if
				not current
				or not physicsRefCurrent
				or not isDragInput(current, input, Enum.UserInputType.MouseMovement) -- inferred equivalent call
			then
				return
			end

			if not current.isTouch and not userInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				letGo(current) -- inferred equivalent call
				return
			end
			local x = input.Position.X
			if not current.isSpinning then
				local difference = Vector2.new(x, input.Position.Y) - current.startPosition
				if difference.Magnitude >= 6 then
					current.hasMoved = true
				end
				if math.abs(x - current.startX) < 6 then
					return
				end
				current.isSpinning = true
				setFocusedId(nil)
				setShowHint(false)
				GetInspectAvatarSpinIntroStore(false).markDragged()

				physicsRefCurrent:dragStart(current.startX, current.startTime)
				physicsRefCurrent:dragMove(x, clock())
				local refCurrent = ref2.current
				if refCurrent then
					refCurrent()
				end
				return
			end
			physicsRefCurrent:dragMove(x, clock())
		end)

		local inputEndedConnection = userInputService.InputEnded:Connect(function(input)
			local current = dragRef.current
			if not current or not isDragInput(current, input, Enum.UserInputType.MouseButton1) then -- inferred equivalent call
				return
			end
			letGo(current) -- inferred equivalent call
			if not current.isSpinning and not current.hasMoved then
				ref.current(current)
			end
		end)

		local windowFocusReleasedConnection = userInputService.WindowFocusReleased:Connect(function()
			local current = dragRef.current
			if current then
				letGo(current) -- inferred equivalent call
			end
		end)

		return function()
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			windowFocusReleasedConnection:Disconnect()

			local current = dragRef.current
			if current then
				letGo(current) -- inferred equivalent call
			end
		end
	end, { userInputService, clock, setFocusedId, setShowHint })

	return { onInputBegan = onInputBegan }
end

return useSpinDragInput