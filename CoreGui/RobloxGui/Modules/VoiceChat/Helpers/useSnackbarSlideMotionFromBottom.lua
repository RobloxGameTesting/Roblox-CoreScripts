local CorePackages = game:GetService("CorePackages")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local React = require(CorePackages.Packages.React)
local Foundation = require(CorePackages.Packages.Foundation)
local Motion = require(CorePackages.Packages.Motion)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)

local function useSnackbarSlideMotionFromBottom(p: number?)
	local tokens = Foundation.Hooks.useTokens()
	local deviceInsets = Responsive.useDeviceInsets()
	local current = React.useRef(UserGameSettings.ReducedMotion).current
	local max = math.max(p or tokens.Padding.XLarge, deviceInsets.bottom)

	local state = React.useMemo(function()
		return Motion.createState({
			anchorPoint = Vector2.new(0.5, 0),
			position = UDim2.fromScale(0.5, 1),
		}, {
			default = {
				duration = if current then 0 else 0.15,
				easingStyle = tokens.Ease.StandardIn,
			},
		})
	end, { tokens, current })

	local state2 = React.useMemo(function()
		return Motion.createState({
			anchorPoint = Vector2.new(0.5, 1),
			position = UDim2.new(0.5, 0, 1, -max),
		}, {
			default = {
				duration = if current then 0 else tokens.Time.Time_200,
				easingStyle = tokens.Ease.StandardOut,
			},
		})
	end, { tokens, current, max })

	local motion, current2 = Motion.useMotion(if current then state2 else state)

	local ref = React.useRef(current2)
	ref.current = current2
	local ref2 = React.useRef(false)

	local ref3 = React.useRef(state2)
	ref3.current = state2

	React.useEffect(function()
		if not ref2.current then
			ref.current(state2)
		end
	end, { state2 })

	local exit = React.useCallback(function(callback)
		ref2.current = true
		ref.current(state, {
			onAnimationComplete = function(p)
				if p == true then
					callback()
				end
			end,
		})
	end, { state })

	local enter = React.useCallback(function()
		if ref2.current then
			ref2.current = false

			ref.current(ref3.current)
		end
	end, {})

	return {
		anchorPoint = motion.anchorPoint,
		position = motion.position,
		enter = enter,
		exit = exit,
	}
end

return useSnackbarSlideMotionFromBottom