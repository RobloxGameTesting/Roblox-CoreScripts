local RunService = game:GetService("RunService")

local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FFlagBuildExperienceWorldJoystick = require(parent.SharedFlags).FFlagBuildExperienceWorldJoystick
local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)

local WorldCutoutTransition = require(script.Parent.WorldCutoutTransition)
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local function toRect(current): Rect? -- 2 equivalent calls inferred from this helper
	if current == nil or current.AbsoluteSize.X <= 1 or current.AbsoluteSize.Y <= 1 then
		return nil
	end
	return Rect.new(current.AbsolutePosition, current.AbsolutePosition + current.AbsoluteSize)
end

local function toUnscrolledRect(current, rect: Rect): Rect -- 1 equivalent call inferred from this helper
	local scrollingFrame = current:FindFirstAncestorWhichIsA("ScrollingFrame")
	if scrollingFrame == nil then
		return rect
	end
	return Rect.new(rect.Min + scrollingFrame.CanvasPosition, rect.Max + scrollingFrame.CanvasPosition)
end

local function useLibraryWorldCutoutViewModel(current)
	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion or UserGameSettings.ReducedMotion
	local ref = React.useRef(WorldCutoutTransition.initialState)
	local phase, setPhase = React.useState(ref.current.phase)
	local isMeasured, setIsMeasured = React.useState(false)
	local cell, setCell = React.useBinding(nil)
	local content, setContent = React.useBinding(nil)
	local motion, current2 = Motion.useMotion({ progress = 0 })
	local progress = motion.progress
	local ref2 = React.useRef(current2)
	ref2.current = current2
	local ref3 = React.useRef(current)
	ref3.current = current
	local isHome = current.isAvailable and current.isHome and current.isOpen and phase == "Home"
	local ref4 = React.useRef(isHome)
	ref4.current = isHome

	local callback = React.useCallback(function(p)
		local current = ref.current
		ref.current = WorldCutoutTransition.reduce(current, p)
		if ref.current.phase ~= current.phase then
			setPhase(ref.current.phase)
		end
		return ref.current
	end, {})

	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(nil)
	local ref7 = React.useRef(nil)
	local ref8 = React.useRef(nil)
	local callback2 = React.useCallback(function()
		local rect = toRect(ref7.current) -- inferred equivalent call
		if rect ~= nil then
			setContent(rect)
		end
		local current = ref5.current
		local rect2 = toRect(current) -- inferred equivalent call
		if current == nil or rect2 == nil then
			return
		end
		setCell(rect2)
		setIsMeasured(true)
		ref6.current = toUnscrolledRect(current, rect2) -- inferred equivalent call
		if ref4.current then
			ref3.current.onViewportRectChanged(ref6.current)
		end
	end, { setCell, setContent })
	local callback3 = React.useCallback(function()
		callback2()
		if ref8.current == nil then
			ref8.current = task.defer(function()
				ref8.current = nil
				callback2()
			end)
		end
	end, { callback2 })
	React.useEffect(function()
		return function()
			if ref8.current ~= nil then
				task.cancel(ref8.current)
				ref8.current = nil
			end
		end
	end, {})

	local onCellRectChanged = React.useCallback(function(current)
		ref5.current = current
		callback3()
	end, { callback3 })

	local onContentRectChanged = React.useCallback(function(current)
		ref7.current = current
		callback3()
	end, { callback3 })

	local enter = React.useCallback(function(): boolean
		local current = ref3.current
		local phase = ref.current.phase

		if
			not current.isAvailable
			or not current.isHome
			or not current.isOpen
			or phase ~= "Home" and phase ~= "Collapsing"
		then
			return false
		end

		callback({ type = "Expand" })
		return true
	end, { callback })

	local exit = React.useCallback(function(): boolean
		local phase = ref.current.phase
		if phase ~= "World" and phase ~= "Expanding" then
			return false
		end
		callback({ type = "Collapse" })
		return true
	end, { callback })

	React.useEffect(
		function()
			if isHome then
				local refCurrent = ref6.current
				if refCurrent ~= nil then
					current.onViewportRectChanged(refCurrent)
				end
			elseif current.isAvailable and current.isOpen and phase == "Home" then
				current.onViewportRectChanged(nil)
			end
		end,
		{
			isHome,
			phase,
			current.isAvailable,
			current.isOpen,
			current.onViewportRectChanged,
			cell,
		}
	)

	React.useEffect(function()
		if
			phase ~= "Home"
			and (not current.isAvailable or not current.isHome or phase == "World" and current.isOpen)
		then
			callback({ type = "Reset" })
		end
	end, { phase, current.isAvailable, current.isHome, current.isOpen, callback })

	React.useEffect(function()
		local transitioning = WorldCutoutTransition.isTransitioning(phase)
		local flag = false
		local heartbeatConnection
		if transitioning then
			heartbeatConnection = RunService.Heartbeat:Connect(function()
				local result = callback({ type = "Progress", progress = progress:getValue() })
				local value = cell:getValue()
				local value2 = content:getValue()
				if WorldCutoutTransition.isTransitioning(result.phase) and value ~= nil and value2 ~= nil then
					ref3.current.onViewportRectChanged(
						WorldCutoutTransition.interpolateRect(value, value2, result.progress)
					)
				end
			end)
		end
		ref2.current(
			Motion.createState({ progress = WorldCutoutTransition.getTarget(phase) }, {
				default = Motion.transition({
					duration = if reducedMotion or not transitioning then 0 else 0.3,
					easingStyle = Enum.EasingStyle.Quad,
				}),
			}),
			{
				onAnimationComplete = function(p)
					if p == true and not flag and ref.current.phase == phase then
						callback({ type = "Settle" })
					end
				end,
			}
		)
		return function()
			flag = true
			if heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
			end
		end
	end, { phase, reducedMotion, progress, cell, content, callback })

	local hole = React.useMemo(function()
		return React.joinBindings({ progress = progress, cell = cell, content = content }):map(function(data): Rect?
			if data.cell == nil or data.content == nil then
				return nil
			end
			local interpolatedRect = WorldCutoutTransition.interpolateRect(data.cell, data.content, data.progress)
			local min = data.content.Min
			return Rect.new(interpolatedRect.Min - min, interpolatedRect.Max - min)
		end)
	end, { progress, cell, content })

	local transitioning = WorldCutoutTransition.isTransitioning(phase)
	local onTransitioningChanged = current.onTransitioningChanged
	React.useEffect(function()
		if FFlagBuildExperienceWorldJoystick and onTransitioningChanged ~= nil then
			onTransitioningChanged(transitioning)
		end
	end, { transitioning, onTransitioningChanged })

	local view

	if current.isAvailable then
		view = {
			isTransitioning = transitioning,
			showHole = transitioning or current.isHome and phase == "Home",
			progress = progress,
			hole = hole,
			onContentRectChanged = onContentRectChanged,
		}
	else
		view = nil
	end

	local v = {
		phase = phase,
		isMeasured = isMeasured,
		enter = enter,
		exit = exit,
		onCellRectChanged = onCellRectChanged,
		view = view,
	}

	return v
end

return useLibraryWorldCutoutViewModel