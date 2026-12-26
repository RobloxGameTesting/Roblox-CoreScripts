local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local React = require(parent.React)
local GetInspectAvatarHeroStore = require(ProfilePlatform.Stores.GetInspectAvatarHeroStore)
local EditProfileBackground = require(parent.EditProfileBackground)
local Types = require(script.Parent.Types)

local v = {
	heroPosition = Vector2.zero,
	heroSize = Vector2.zero,
	rootHeight = 0,
	progress = 0,
}

local function ease(progress: number) -- 2 equivalent calls inferred from this helper
	return TweenService:GetValue(progress, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)
end

local function panelTop(p) -- 2 equivalent calls inferred from this helper
	return p.heroPosition.Y + p.heroSize.Y
end

local function useInspectAvatarSlideIn(data)
	local serviceOverrides = data.serviceOverrides
	local runService =
		if serviceOverrides and serviceOverrides.runService then serviceOverrides.runService else RunService
	local userInputService = if serviceOverrides and serviceOverrides.userInputService
		then serviceOverrides.userInputService
		else UserInputService

	local clock = if serviceOverrides and serviceOverrides.clock then serviceOverrides.clock else os.clock
	local scene = data.scene

	local result = React.useState(function()
		return {
			isInstant = data.reducedMotion == true,
			keepScroll = data.keepScroll == true,
		}
	end)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(0)

	local ref3 = React.useRef(nil)
	local state, setState = React.useBinding(v)
	local isClosing, setIsClosing = React.useState(false)
	local ref4 = React.useRef(false)
	local ref5 = React.useRef(false)
	local ref6 = React.useRef(data.onClosed)
	ref6.current = data.onClosed

	local ref7 = React.useRef(nil)

	React.useEffect(function()
		if not scene then
			if ref4.current and not ref5.current then
				ref5.current = true
				ref6.current()
			end
			return nil
		end
		local viewportFrame = scene.viewportFrame
		local scrollingFrame =
			if result.keepScroll then nil else viewportFrame:FindFirstAncestorWhichIsA("ScrollingFrame")
		local current = ref7.current
		local current2

		if current and current.scene == scene then
			current2 = current
		else
			current2 = {
				scene = scene,
				progress = 0,
				startCanvas = if scrollingFrame and scrollingFrame.CanvasPosition.Y > 0
					then scrollingFrame.CanvasPosition
					else nil,
			}
		end
		ref7.current = current2
		local v2 = v

		local name = "InspectAvatarSlideIn_" .. HttpService:GenerateGUID(false)

		local v3 = if result.isInstant then 0.001 else 0.32
		local v4 = if result.isInstant then 0.001 else 0.26

		runService:BindToRenderStep(name, Enum.RenderPriority.Last.Value, function(dt: number)
			local current = ref4.current
			local refCurrent = ref.current
			local current3 = ref3.current
			if refCurrent and current3 and not current then
				local current4 = math.max(1, ref2.current)
				local remaining = 1 - math.clamp(refCurrent.offset / current4, 0, 1)
				current2.progress = 1 - (1 - remaining) ^ (1 / 3)
			elseif current then
				current2.progress = math.max(0, current2.progress - dt / v4)
			else
				current2.progress = math.min(1, current2.progress + dt / v3)
			end
			local progress = current2.progress
			local progress2 = ease(progress) -- inferred equivalent call
			local startCanvas = current2.startCanvas
			if scrollingFrame and startCanvas and not current then
				scrollingFrame.CanvasPosition = Vector2.new(startCanvas.X, startCanvas.Y * (1 - progress2))
				if progress2 >= 1 then
					current2.startCanvas = nil
				end
			end

			if current3 then
				local offset = viewportFrame.AbsolutePosition - current3.AbsolutePosition
				local absoluteSize = viewportFrame.AbsoluteSize
				local y = current3.AbsoluteSize.Y
				ref2.current = math.max(0, y - (offset.Y + absoluteSize.Y))

				if
					offset ~= v2.heroPosition
					or absoluteSize ~= v2.heroSize
					or y ~= v2.rootHeight
					or progress2 ~= v2.progress
				then
					v2 = {
						heroPosition = offset,
						heroSize = absoluteSize,
						rootHeight = y,
						progress = progress2,
					}
					setState(v2)
				end
			end

			if current and progress <= 0 and not ref5.current then
				ref5.current = true
				ref6.current()
			end
		end)

		return function()
			runService:UnbindFromRenderStep(name)
		end
	end, { scene, runService, setState, result })

	local callback = React.useCallback(function()
		if ref4.current then
			return
		end
		ref4.current = true
		setIsClosing(true)
		if not scene then
			ref5.current = true
			ref6.current()
		end
	end, { scene })

	local ref8 = React.useRef(callback)
	ref8.current = callback

	local onHandleInputBegan = React.useCallback(function(_, input)
		if not scene or ref4.current or ref.current then
			return
		end
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		if not isTouch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end
		local current = ref7.current
		local v = if current then (1 - ease(current.progress)) * ref2.current else 0 -- inferred equivalent call
		ref.current = {
			input = input,
			isTouch = isTouch,
			startY = input.Position.Y,
			startOffset = v,
			offset = v,
			lastY = input.Position.Y,
			lastTime = clock(),
			velocity = 0,
		}
	end, { scene, clock })

	React.useEffect(function()
		local function isHandleInput(current, input, userInputType): boolean -- 2 equivalent calls inferred from this helper
			if current.isTouch then
				return input == current.input
			end
			return input.UserInputType == userInputType
		end
		local function letGo(current) -- 3 equivalent calls inferred from this helper
			ref.current = nil
			local velocity = if clock() - current.lastTime > 0.1 then 0 else current.velocity
			local clamped = math.max(80, ref2.current * 0.25)
			if current.offset > current.startOffset and clamped <= current.offset or velocity >= 800 then
				ref8.current()
			end
		end
		local inputChangedConnection = userInputService.InputChanged:Connect(function(input)
			local current = ref.current
			if not current or not isHandleInput(current, input, Enum.UserInputType.MouseMovement) then -- inferred equivalent call
				return
			end

			if not current.isTouch and not userInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				letGo(current) -- inferred equivalent call
				return
			end
			local lastTime = clock()
			local y = input.Position.Y
			local difference = lastTime - current.lastTime
			if difference > 0 then
				current.velocity = (y - current.lastY) / difference
			end
			current.lastY = y
			current.lastTime = lastTime
			current.offset = math.max(0, current.startOffset + y - current.startY)
		end)
		local inputEndedConnection = userInputService.InputEnded:Connect(function(input)
			local current = ref.current
			if not current or not isHandleInput(current, input, Enum.UserInputType.MouseButton1) then -- inferred equivalent call
				return
			end
			letGo(current) -- inferred equivalent call
		end)
		local windowFocusReleasedConnection = userInputService.WindowFocusReleased:Connect(function()
			local current = ref.current
			if current then
				letGo(current) -- inferred equivalent call
			end
		end)
		return function()
			inputChangedConnection:Disconnect()
			inputEndedConnection:Disconnect()
			windowFocusReleasedConnection:Disconnect()
			ref.current = nil
		end
	end, { userInputService, clock })

	local result2 = React.useMemo(function()
		return {
			heroPosition = state:map(function(value)
				return UDim2.fromOffset(value.heroPosition.X, value.heroPosition.Y)
			end),
			heroSize = state:map(function(value)
				return UDim2.fromOffset(value.heroSize.X, value.heroSize.Y)
			end),
			panelPosition = state:map(function(data): UDim2
				local panelTop2 = panelTop(data) -- inferred equivalent call
				local clamped = math.max(0, data.rootHeight - panelTop2)
				return UDim2.fromOffset(data.heroPosition.X, panelTop2 + (1 - data.progress) * clamped)
			end),
			panelSize = state:map(function(value)
				return UDim2.fromOffset(value.heroSize.X, math.max(0, value.rootHeight - panelTop(value))) -- inferred equivalent call
			end),
			chromeFade = state:map(function(value)
				return value.progress
			end),
		}
	end, { state })

	local userId = data.userId
	React.useEffect(function()
		if not scene then
			return nil
		end
		local inspectAvatarHeroStore = GetInspectAvatarHeroStore(false)
		local chromeFade = result2.chromeFade
		inspectAvatarHeroStore.setChromeFade(userId, chromeFade)
		return function()
			if inspectAvatarHeroStore.getChromeFades(false)[userId] == chromeFade then
				inspectAvatarHeroStore.setChromeFade(userId, nil)
			end
		end
	end, { scene, userId, result2 })

	return {
		scene = scene,
		rootRef = ref3,
		heroPosition = result2.heroPosition,
		heroSize = result2.heroSize,
		panelPosition = result2.panelPosition,
		panelSize = result2.panelSize,
		isClosing = isClosing,
		requestClose = callback,
		onHandleInputBegan = onHandleInputBegan,
	}
end

return useInspectAvatarSlideIn