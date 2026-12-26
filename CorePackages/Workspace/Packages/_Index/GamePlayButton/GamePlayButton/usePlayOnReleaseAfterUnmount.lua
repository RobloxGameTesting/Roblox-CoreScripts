local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local UserInputService = game:GetService("UserInputService")
local React = require(parent.React)
local PressCaptureUtils = require(script.Parent.PressCaptureUtils)

local isPointInsideBounds = PressCaptureUtils.isPointInsideBounds
local getInputPosition = PressCaptureUtils.getInputPosition
local isPressInput = PressCaptureUtils.isPressInput

local function disconnectGlobalInputEnded(current) -- 1 equivalent call inferred from this helper
	if current.inputEndedConnection then
		current.inputEndedConnection:Disconnect()
		current.inputEndedConnection = nil
	end
end

local function disconnectInstanceListeners(state) -- 4 equivalent calls inferred from this helper
	if state.destroyingConnection then
		state.destroyingConnection:Disconnect()
		state.destroyingConnection = nil
	end
	if state.instanceInputEndedConnection then
		state.instanceInputEndedConnection:Disconnect()
		state.instanceInputEndedConnection = nil
	end
end

local function clearPressTracking(current) -- 2 equivalent calls inferred from this helper
	current.isPressed = false
	current.boundsPosition = nil
	current.boundsSize = nil
	disconnectInstanceListeners(current) -- inferred equivalent call
end

local function disconnectAllPressCapture(current) -- 4 equivalent calls inferred from this helper
	clearPressTracking(current) -- inferred equivalent call
	disconnectGlobalInputEnded(current) -- inferred equivalent call
end

return function(current)
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef({
		isPressed = false,
		boundsPosition = nil,
		boundsSize = nil,
		destroyingConnection = nil,
		inputEndedConnection = nil,
		instanceInputEndedConnection = nil,
	})

	local ref3 = React.useRef(nil)
	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(false)

	local onActivated = React.useCallback(function()
		local current = ref2.current

		if not current.isPressed then
			ref5.current = false
		elseif ref5.current then
			return
		end
		ref5.current = true
		disconnectAllPressCapture(current) -- inferred equivalent call
		ref.current()
	end, {})

	local callback = React.useCallback(function(p)
		local current = ref2.current
		if not current.isPressed or not current.boundsPosition or not current.boundsSize then
			disconnectAllPressCapture(current) -- inferred equivalent call
			return
		end

		local inputPosition = getInputPosition(p)
		if isPointInsideBounds(inputPosition, current.boundsPosition, current.boundsSize) then
			onActivated()
			return
		end
		disconnectAllPressCapture(current) -- inferred equivalent call
	end, { onActivated })

	local callback2 = React.useCallback(function()
		local current = ref2.current
		if current.inputEndedConnection then
			return
		end

		current.inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
			if not isPressInput(input) then
				return
			end
			callback(input)
		end)
	end, { callback })

	local callback3 = React.useCallback(function(instance)
		if instance == nil then
			return function() end
		end

		local function onPressInstanceDestroyed()
			if not ref2.current.isPressed then
				return
			end
			disconnectInstanceListeners(ref2.current) -- inferred equivalent call
			callback2()
		end

		local inputBeganConnection = instance.InputBegan:Connect(function(input)
			if not isPressInput(input) then
				return
			end

			local current = ref2.current
			ref5.current = false
			current.isPressed = true
			current.boundsPosition = instance.AbsolutePosition
			current.boundsSize = instance.AbsoluteSize
			disconnectInstanceListeners(current) -- inferred equivalent call

			current.destroyingConnection = instance.Destroying:Connect(onPressInstanceDestroyed)
			current.instanceInputEndedConnection = instance.InputEnded:Connect(function(input)
				if not isPressInput(input) then
					return
				end
				if ref2.current.isPressed then
					disconnectAllPressCapture(ref2.current) -- inferred equivalent call
				end
			end)
		end)

		return function()
			inputBeganConnection:Disconnect()
		end
	end, { callback2 })

	local playButtonRef = React.useCallback(function(guiObject)
		if ref3.current then
			ref3.current()
			ref3.current = nil
		end

		if guiObject and guiObject:IsA("GuiObject") then
			ref3.current = callback3(guiObject)
		end
	end, { callback3 })

	local loadingCaptureRef = React.useCallback(function(guiObject)
		if ref4.current then
			ref4.current()
			ref4.current = nil
		end

		if guiObject and guiObject:IsA("GuiObject") then
			ref4.current = callback3(guiObject)
		end
	end, { callback3 })

	React.useEffect(function()
		return function()
			if ref3.current then
				ref3.current()
				ref3.current = nil
			end
			if ref4.current then
				ref4.current()
				ref4.current = nil
			end

			local current = ref2.current
			if current.isPressed and not current.inputEndedConnection then
				disconnectInstanceListeners(current) -- inferred equivalent call
				callback2()
			elseif not current.inputEndedConnection then
				clearPressTracking(current) -- inferred equivalent call
			end
		end
	end, { callback2 })

	return {
		onActivated = onActivated,
		playButtonRef = playButtonRef,
		loadingCaptureRef = loadingCaptureRef,
	}
end