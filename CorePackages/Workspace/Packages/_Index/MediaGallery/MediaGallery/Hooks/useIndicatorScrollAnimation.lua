local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local AppCommonLib = require(parent.AppCommonLib)

local MediaGalleryConstants = require(MediaGallery.MediaGalleryConstants)

local MAX_VISIBLE_INDICATORS = MediaGalleryConstants.MAX_VISIBLE_INDICATORS

local function getFirstVisibleIndex(numberOfItems: number, p: number, kind: string): number -- 2 equivalent calls inferred from this helper
	if numberOfItems <= MAX_VISIBLE_INDICATORS then
		return 1
	end

	if kind == "Right" then
		local min = math.min(p, numberOfItems - 2)
		return math.max(1, min - MAX_VISIBLE_INDICATORS + 2 + 1)
	end
	local v = numberOfItems - MAX_VISIBLE_INDICATORS + 1
	local clamped = math.max(p, 3)
	return math.min(v, clamped - 2)
end

local function useIndicatorScrollAnimation(data)
	local currentItemIndex, setCurrentItemIndex = React.useState(data.startIndex)
	local previousItemIndex, setPreviousItemIndex = React.useState(data.startIndex)
	local firstVisibleIndex, setFirstVisibleIndex = React.useState(1)

	local canvasPositionBinding, setCanvasPositionBinding = React.useBinding(Vector2.new(0, 0))
	local state, setState = React.useState(false)
	local animationProgressBinding, setAnimationProgressBinding = React.useBinding(0)

	local callback = React.useCallback(function(x: number)
		return Vector2.new((x - 1) * (data.indicatorSize + data.indicatorPadding), 0)
	end, { data.indicatorSize, data.indicatorPadding })

	React.useEffect(function()
		local firstVisibleIndex = getFirstVisibleIndex(data.numberOfItems, data.startIndex, "Right") -- inferred equivalent call

		setCanvasPositionBinding(callback(firstVisibleIndex))
		setFirstVisibleIndex(firstVisibleIndex)
		setAnimationProgressBinding(1)
		setPreviousItemIndex(data.startIndex)
		setCurrentItemIndex(data.startIndex)
	end, { data.numberOfItems, data.startIndex, callback })

	React.useEffect(function()
		local scrolledSignalConnection = data.scrolledSignal:connect(function(p: number)
			setCurrentItemIndex(function(p2): number
				local text = p2 < p and "Right" or "Left"
				setPreviousItemIndex(p2)
				setFirstVisibleIndex(getFirstVisibleIndex(data.numberOfItems, p, text)) -- inferred equivalent call
				setState(true)
				return p
			end)
		end)

		return function()
			if scrolledSignalConnection ~= nil then
				scrolledSignalConnection:disconnect()
				scrolledSignalConnection = nil
			end
		end
	end, { data.numberOfItems, data.scrolledSignal })

	React.useEffect(
		function()
			if not state then
				return
			end

			local singleMotor = Otter.createSingleMotor(0)
			singleMotor:setGoal(if data.useSpring then Otter.spring(1, data.springConfig) else Otter.instant(1))

			local value = canvasPositionBinding:getValue()
			local result = callback(firstVisibleIndex)

			singleMotor:onStep(function(alpha: number)
				setAnimationProgressBinding(alpha)
				setCanvasPositionBinding(value:Lerp(result, alpha))
			end)

			singleMotor:onComplete(function()
				setState(false)
			end)

			return function()
				singleMotor:destroy()
			end
		end,
		{
			data.useSpring,
			data.springConfig,
			state,
			firstVisibleIndex,
			callback,
		}
	)

	return {
		currentItemIndex = currentItemIndex,
		previousItemIndex = previousItemIndex,
		firstVisibleIndex = firstVisibleIndex,
		animationProgressBinding = animationProgressBinding,
		canvasPositionBinding = canvasPositionBinding,
	}
end

return useIndicatorScrollAnimation