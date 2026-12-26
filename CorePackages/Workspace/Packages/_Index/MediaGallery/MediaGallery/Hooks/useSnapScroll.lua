local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local Otter = require(parent.Otter)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local MediaGalleryTypes = require(MediaGallery.MediaGalleryTypes)

local function useSnapScroll(data)
	local state, setState = React.useState(data.targetIndex or 1)

	local ref = React.useRef(state)
	ref.current = state

	local absoluteSizeBinding, setAbsoluteSizeBinding = React.useBinding(Vector2.new(0, 0))
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(false)
	local ref4 = React.useRef(nil)

	local callback = React.useCallback(function(p: number): Vector2
		if p == 1 then
			return Vector2.new(0, 0)
		end
		local x = absoluteSizeBinding:getValue().X + data.itemPadding
		return Vector2.new(x, 0)
	end, { data.itemPadding })

	local canvasPosition, setCanvasPosition = React.useBinding(callback(state))

	React.useEffect(function()
		if absoluteSizeBinding:getValue().X > 0 then
			setCanvasPosition(callback(state))
		end
	end, { callback, state })

	local ref5 = React.useRef(Signal.new())

	local scrollInDirection = React.useCallback(
		function(kind, flag: boolean?)
			if ref3.current then
				return
			end

			local value = canvasPosition:getValue()
			local x = absoluteSizeBinding:getValue().X + data.itemPadding
			local current = ref.current
			local current2, v

			if kind == "Right" then
				current2 = current + 1
				v = value + Vector2.new(x, 0)
			else
				current2 = current - 1
				v = value - Vector2.new(x, 0)
			end

			if current2 < 1 or current2 > data.itemCount then
				return
			end

			ref3.current = true
			ref5.current:fire(current2)

			if ref4.current then
				ref4.current:destroy()
			end

			local singleMotor = Otter.createSingleMotor(0)
			ref4.current = singleMotor

			singleMotor:onStep(function(alpha: number)
				setCanvasPosition(value:Lerp(v, alpha))
			end)

			singleMotor:onComplete(function()
				ref3.current = false
				ref4.current = nil
				ref.current = current2
				setState(current2)

				if data.onScrollComplete then
					data.onScrollComplete(current2, flag)
				end
			end)

			if data.springConfig then
				singleMotor:setGoal(Otter.spring(1, data.springConfig))
			else
				singleMotor:setGoal(Otter.instant(1))
			end
		end,
		{
			data.itemCount,
			data.itemPadding,
			data.springConfig,
			data.onScrollComplete,
			canvasPosition,
		}
	)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setAbsoluteSizeBinding(guiObject.AbsoluteSize)
		if not ref3.current then
			setCanvasPosition(callback(ref.current))
		end
	end, { callback })

	React.useEffect(function()
		setState(data.targetIndex or 1)
	end, { data.targetIndex })

	React.useEffect(function()
		return function()
			if ref4.current then
				ref4.current:destroy()
				ref4.current = nil
			end
		end
	end, {})

	return {
		currentIndex = state,
		canvasPosition = canvasPosition,
		scrolledSignal = ref5.current,
		scrollingFrameRef = ref2,
		absoluteSizeBinding = absoluteSizeBinding,
		scrollInDirection = scrollInDirection,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}
end

return useSnapScroll