local Package = script.Parent.Parent
local parent = Package.Parent

local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local UserInputService = game:GetService("UserInputService")

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local Responsive = require(parent.Responsive)
local RoactUtils = require(parent.RoactUtils)
local SocialCommon = require(parent.SocialCommon)

local useAnalytics = require(Package.Analytics.useAnalytics)
local useBinding = React.useBinding
local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local useEventConnection = ReactUtils.useEventConnection
local useIsHovered = SocialCommon.Hooks.useIsHovered
local useIsTouchDown = SocialCommon.Hooks.useIsTouchDown
local useLastInput = Responsive.useLastInput

local EventNames = require(Package.Analytics.EventNames)
local getClosestItemToCenter = require(Package.Utils.getClosestItemToCenter)

local FFlagUseMediaPlayerInCarousel = require(parent.SharedFlags).FFlagUseMediaPlayerInCarousel

local options = {
	dampingRatio = 1,
	frequency = 4,
}

local function isWithinEpsilon(p: number, p2: number, p3: number): boolean -- 1 equivalent call inferred from this helper
	return math.abs(p - p2) < p3
end

local function createController(carouselRef, ref, callback)
	local renderSteppedConnection
	local flag = false
	local currentSingleMotor
	local isNavigationLocked = false
	local v = 0
	local wasTouched = false

	local function getWasTouched()
		return wasTouched
	end

	local function resetTouchState() -- 1 equivalent call inferred from this helper
		flag = false
		wasTouched = false
	end

	local function getIsNavigationLocked() -- 1 equivalent call inferred from this helper
		return isNavigationLocked
	end

	local function setIsNavigationLocked(isNavigationLocked2: boolean) -- 3 equivalent calls inferred from this helper
		if isNavigationLocked2 == true then
			resetTouchState() -- inferred equivalent call
		end
		isNavigationLocked = isNavigationLocked2
	end

	local function resetMotor(x: number, callback, fn) -- 2 equivalent calls inferred from this helper
		if currentSingleMotor then
			currentSingleMotor:destroy()
			currentSingleMotor = nil
		end

		local singleMotor = Otter.createSingleMotor(x)
		currentSingleMotor = singleMotor
		singleMotor:onStep(function(p)
			if currentSingleMotor ~= singleMotor then
				singleMotor:destroy()
				return
			end

			if flag then
				singleMotor:destroy()
				currentSingleMotor = nil
				return
			end

			local x2 = if isWithinEpsilon(p, v, 0.5) then v else p -- inferred equivalent call
			if callback and callback(x, x2) then
				return
			end

			if carouselRef.current then
				carouselRef.current.CanvasPosition = Vector2.new(x2, 0)
			end
		end)

		if fn then
			singleMotor:onComplete(fn)
		end

		singleMotor:start()
	end
	local function setGoal(vector2: Vector2, p: number, flag: boolean) -- 3 equivalent calls inferred from this helper
		if not currentSingleMotor then
			return
		end
		assert(currentSingleMotor ~= nil, "setGoal called before resetMotor")

		v = vector2.X * (p - 1)

		if flag then
			currentSingleMotor:setGoal(Otter.instant(v))
		else
			currentSingleMotor:setGoal(Otter.spring(v, options))
		end
	end

	local function handleDeleteTransition(callback, callback2, vector: Vector2, p: number, flag: boolean, callback3)
		local current = carouselRef.current
		local refCurrent = ref.current
		if not current or not refCurrent then
			return
		end
		assert(current ~= nil, "carousel should exist")
		assert(refCurrent ~= nil, "selectedItem should exist")

		local scrollingEnabled = current.ScrollingEnabled
		current.ScrollingEnabled = false
		setIsNavigationLocked(true) -- inferred equivalent call

		local function handleDeleteNextImageMovement()
			local function onStep(a: number, b: number): boolean
				local difference = math.abs(a - b)
				local xOffset = math.round(vector.X - difference)
				refCurrent.Size = UDim2.fromOffset(xOffset, vector.Y)

				return p == 1
			end

			resetMotor(current.CanvasPosition.X, onStep, function()
				callback3()
				refCurrent.Visible = false
				callback(1)
				setIsNavigationLocked(false) -- inferred equivalent call
				current.ScrollingEnabled = scrollingEnabled
			end)

			setGoal(vector, p - 1, flag or UserGameSettings.ReducedMotion)
		end

		local function handleDeleteImagesFadeIn()
			if not callback2 then
				return
			end
			assert(callback2 ~= nil, "setPostDeletionItemBinding should exist")
			local function fn(_, _: number): boolean
				return p == 1
			end

			resetMotor(current.CanvasPosition.X, fn, function()
				callback3()
				refCurrent.Visible = false
				local singleMotor = Otter.createSingleMotor(0)
				singleMotor:onStep(function(p)
					callback(p)
					callback2(1)
				end)
				singleMotor:onComplete(function()
					setIsNavigationLocked(false) -- inferred equivalent call
					current.ScrollingEnabled = scrollingEnabled
				end)
				singleMotor:setGoal(Otter.spring(1, { frequency = 2 }))
			end)

			setGoal(vector, p - 1, true) -- inferred equivalent call
		end

		local function handleDeleteNextImageFadeOut()
			if not callback2 then
				return
			end
			assert(callback2 ~= nil, "setPostDeletionItemBinding should exist")
			local singleMotor = Otter.createSingleMotor(1)
			singleMotor:onStep(callback2)
			singleMotor:onComplete(handleDeleteImagesFadeIn)
			singleMotor:setGoal(Otter.spring(0, { frequency = 6 }))
		end

		local singleMotor = Otter.createSingleMotor(1)
		singleMotor:onStep(callback)
		local frequency

		if UserGameSettings.ReducedMotion then
			frequency = 6
			singleMotor:onComplete(handleDeleteNextImageFadeOut)
		else
			frequency = 4
			singleMotor:onComplete(handleDeleteNextImageMovement)
		end
		singleMotor:setGoal(Otter.spring(0, { frequency = frequency }))
	end

	local function handleInertialMove(vector2: Vector2, delta: number)
		local current = carouselRef.current
		if flag or not current then
			return
		end

		assert(current ~= nil, "carousel should not be nil")

		local v = -current:GetSampledInertialVelocity().X
		current:ClearInertialScrolling()

		local closestItemToCenter, v2 = getClosestItemToCenter(vector2, current)
		if math.abs(v) < 60 and closestItemToCenter == delta then
			if v2 > 0.5 then
				resetMotor(current.CanvasPosition.X) -- inferred equivalent call
				setGoal(vector2, delta) -- inferred equivalent call
			end

			return
		end

		if renderSteppedConnection then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		end

		renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
			local current = carouselRef.current
			if not current or flag then
				assert(renderSteppedConnection ~= nil, "handleInertialMoveConn should exist")
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil
				return
			end

			assert(current ~= nil, "carousel should not be nil")

			local closestItemToCenter, v3 = getClosestItemToCenter(vector2, current)

			if math.abs(v) < 60 then
				assert(renderSteppedConnection ~= nil, "handleInertialMoveConn should exist")
				renderSteppedConnection:Disconnect()
				renderSteppedConnection = nil

				if closestItemToCenter == delta then
					resetMotor(current.CanvasPosition.X) -- inferred equivalent call
					setGoal(vector2, delta) -- inferred equivalent call
				else
					callback(closestItemToCenter)
				end

				return
			end

			local canvasPosition = current.CanvasPosition + Vector2.new(v * dt, 0)
			current.CanvasPosition = canvasPosition

			local halfX = vector2.X / 2
			local clamped = math.max(v3 / halfX * 1.25, 0.85)

			local v4 = if math.abs(v) < 120 then 0.7 else clamped * 0.95

			v *= v4 ^ (dt / (1 / 60))
		end)
	end

	local function onInputBegan(_, input)
		if getIsNavigationLocked() then -- inferred equivalent call
			return
		end

		if input.UserInputType == Enum.UserInputType.Touch then
			flag = true
			wasTouched = true
		end
	end

	local controller = {
		carouselRef = carouselRef,
		getWasTouched = getWasTouched,
		getIsNavigationLocked = getIsNavigationLocked,
		handleDeleteTransition = handleDeleteTransition,
		handleInertialMove = handleInertialMove,
		onInputBegan = onInputBegan,
		resetMotor = resetMotor,
		resetTouchState = resetTouchState,
		setGoal = setGoal,
		setIsNavigationLocked = setIsNavigationLocked,
	}

	controller.resetMotor(0)

	return controller
end

return function(vector2: Vector2, p: number, callback)
	local analytics = useAnalytics()
	local selectedItemFadeOutBinding, setSelectedItemFadeOutBinding = useBinding(1)

	local postDeletionItemBinding, setPostDeletionItemBinding = useBinding(1)
	local ref = React.useRef(nil)
	local isHovered, fn, fn2 = useIsHovered()
	local isTouchDown = useIsTouchDown()
	local ref2 = React.useRef(nil)
	local lastInput = useLastInput()

	local ref3 = React.useRef(nil)

	if ref3.current == nil then
		ref3.current = createController(ref, ref2, callback)
	end

	local current = ref3.current
	assert(current ~= nil, "carouselController should exist")

	React.useEffect(function()
		local refCurrent = ref.current
		if not refCurrent then
			return
		end
		assert(refCurrent ~= nil, "carousel should exist")

		local flag = false
		if UserGameSettings.ReducedMotion then
			flag = true
		end
		current.resetMotor(refCurrent.CanvasPosition.X)
		current.setGoal(vector2, p, flag)
	end, { p })

	useEffectOnce(function()
		current.setGoal(vector2, p, true)
	end, p ~= nil)

	React.useEffect(function()
		current.setGoal(vector2, p, true)
	end, { vector2 })

	React.useEffect(function()
		if not isTouchDown and current.getWasTouched() then
			current.resetTouchState()
			current.handleInertialMove(vector2, p)
		end
	end, { isTouchDown })

	local callback2 = React.useCallback(function(x: number)
		local refCurrent = ref.current
		if not refCurrent then
			return
		end
		assert(refCurrent ~= nil, "carousel should exist")

		if current.getIsNavigationLocked() then
			return
		end

		local closestItemToCenter = getClosestItemToCenter(vector2, refCurrent)
		if isHovered and x > 0 then
			callback(closestItemToCenter - 1)
		elseif isHovered and x < 0 then
			callback(closestItemToCenter + 1)
		end
	end, { isHovered, vector2 })

	useEventConnection(UserInputService.PointerAction, callback2)

	local callback3 = React.useCallback(function(swipeDirection)
		if not UserGameSettings.ReducedMotion then
			return
		end
		local refCurrent = ref.current
		if not refCurrent then
			return
		end
		assert(refCurrent ~= nil, "carousel should exist")

		if current.getIsNavigationLocked() then
			return
		end

		local closestItemToCenter = getClosestItemToCenter(vector2, refCurrent)
		if swipeDirection == Enum.SwipeDirection.Left then
			callback(closestItemToCenter + 1)
		elseif swipeDirection == Enum.SwipeDirection.Right then
			callback(closestItemToCenter - 1)
		end
	end, {})

	useEventConnection(UserInputService.TouchSwipe, callback3)

	React.useEffect(function()
		ContextActionService:BindCoreAction(
			"CapturesCarouselNavigateShortcutAction",
			function(_, userInputState, input)
				local refCurrent = ref.current
				if not refCurrent then
					return
				end
				assert(refCurrent ~= nil, "carousel should exist")

				if current.getIsNavigationLocked() then
					return
				end

				if userInputState == Enum.UserInputState.End then
					analytics.fireEvent(EventNames.CapturesCarouselNavigatedByKeyboard)
					local closestItemToCenter = getClosestItemToCenter(vector2, refCurrent)
					if input.KeyCode == Enum.KeyCode.Left then
						callback(closestItemToCenter - 1)
					elseif input.KeyCode == Enum.KeyCode.Right then
						callback(closestItemToCenter + 1)
					end
				end
			end,
			false,
			Enum.KeyCode.Left,
			Enum.KeyCode.Right
		)

		return function()
			ContextActionService:UnbindCoreAction("CapturesCarouselNavigateShortcutAction")
		end
	end, {})

	local carouselInputBegan = React.useCallback(function(a, b)
		if current.getIsNavigationLocked() then
			return
		end

		if UserGameSettings.ReducedMotion then
			fn(a, b)
			return
		end

		current.onInputBegan(a, b)
		fn(a, b)
	end, { current.onInputBegan, fn })

	local carouselInputEnded = React.useCallback(function(a, b)
		if FFlagUseMediaPlayerInCarousel and lastInput == "Touch" and not current.getWasTouched() then
			current.onInputBegan(a, b)
		end
		fn2(a, b)
	end, { fn2 })

	local deleteSelectedItem = React.useCallback(function(p2)
		current.handleDeleteTransition(
			setSelectedItemFadeOutBinding,
			setPostDeletionItemBinding,
			vector2,
			p,
			false,
			p2
		)
	end, { vector2, p, setSelectedItemFadeOutBinding })

	return {
		carouselInputBegan = carouselInputBegan,
		carouselInputEnded = carouselInputEnded,
		carouselRef = ref,
		deleteSelectedItem = deleteSelectedItem,
		postDeletionItemBinding = postDeletionItemBinding,
		selectedItemFadeOutBinding = selectedItemFadeOutBinding,
		selectedItemRef = ref2,
		setIsNavigationLocked = current.setIsNavigationLocked,
	}
end