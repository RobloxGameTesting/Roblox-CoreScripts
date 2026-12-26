local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local Motion = require(parent.Motion)
local React = require(parent.React)

local View = Foundation.View

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local function HeightReveal(props)
	local tokens = Foundation.Hooks.useTokens()
	local isOpen = props.isOpen
	local isHeldOpen = props.isHeldOpen == true
	local current = isOpen or isHeldOpen

	local reducedMotion = Foundation.Hooks.usePreferences().reducedMotion or UserGameSettings.ReducedMotion
	local state, setState = React.useBinding(0)
	local state2, setState2 = React.useState({ isMounted = current, isAnimating = false })
	local motion, fn = Motion.useMotion({ progress = if current then 1 else 0 })
	local ref = React.useRef(current)
	local ref2 = React.useRef(isOpen)
	local ref3 = React.useRef(isHeldOpen)

	local ref4 = React.useRef(0)

	local result = React.useMemo(function()
		local standardOut = tokens.Ease.StandardOut
		local default = Motion.transition({
			duration = if reducedMotion then 0 else tokens.Time.Time_200,
			easingStyle = standardOut,
		})

		local default2 = Motion.transition({ duration = 0, easingStyle = standardOut })
		return {
			open = Motion.createState({ progress = 1 }, { default = default }),
			closed = Motion.createState({ progress = 0 }, { default = default }),
			openAtOnce = Motion.createState({ progress = 1 }, { default = default2 }),
			closedAtOnce = Motion.createState({ progress = 0 }, { default = default2 }),
		}
	end, { reducedMotion, tokens })

	React.useLayoutEffect(function()
		return function()
			ref4.current += 1
		end
	end, {})

	React.useLayoutEffect(function()
		local flag = ref2.current ~= isOpen
		local flag2 = ref3.current ~= isHeldOpen
		ref2.current = isOpen
		ref3.current = isHeldOpen
		if ref.current == current then
			if current and not isOpen and (flag or flag2) then
				ref4.current += 1
				setState2(function(p)
					return if p.isAnimating then { isMounted = true, isAnimating = false } else p
				end)
				fn(result.openAtOnce)
			end
			return
		end
		ref.current = current
		ref4.current += 1
		local refCurrent = ref4.current

		if reducedMotion or not flag or flag2 then
			setState2({ isMounted = current, isAnimating = false })
			fn(if current then result.openAtOnce else result.closedAtOnce)
			return
		end

		local v = if current then result.open else result.closed
		setState2({ isMounted = true, isAnimating = true })
		fn(v, {
			onAnimationComplete = function(p)
				if p == true and ref4.current == refCurrent then
					setState2({ isMounted = current, isAnimating = false })
				end
			end,
		})
	end, { current, isOpen, isHeldOpen, reducedMotion, result, fn })

	local result2 = React.useMemo(function()
		return React.joinBindings({ motion.progress, state }):map(function(list)
			return UDim2.new(1, 0, 0, math.round(list[1] * list[2]))
		end)
	end, { motion.progress, state })
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.Y)
	end, { setState })

	if not state2.isMounted then
		return nil
	end
	local isAnimating = state2.isAnimating

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col",
		Size = if isAnimating then result2 else UDim2.fromScale(1, 0),
		AutomaticSize = if isAnimating then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
		ClipsDescendants = isAnimating,
		testId = props.testId or "HeightReveal",
	}, {
		Content = React.createElement(View, {
			tag = "col size-full-0 auto-y",
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, props.children),
	})
end

return HeightReveal