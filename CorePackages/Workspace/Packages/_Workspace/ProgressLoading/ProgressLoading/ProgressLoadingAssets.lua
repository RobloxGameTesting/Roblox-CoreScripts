local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local Motion = require(parent.Motion)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Progress = Foundation.Progress
local ProgressShape = Foundation.Enums.ProgressShape
local useTokens = Foundation.Hooks.useTokens

local computeSpan = require(script.Parent.computeSpan)
local Constants = require(script.Parent.Constants)

local states = {
	visible = Motion.createState({
		groupTransparency = 0,
		barScale = 1,
	}),
	hidden = Motion.createState(
		{ groupTransparency = 1, barScale = 0 },
		{
			default = Motion.transition({ duration = 0.1 }),
		}
	),
}

local function ProgressLoadingAssets(props)
	local tokens = useTokens()
	local scale = tokens.Config.UI.Scale

	local motion, fn = Motion.useMotion(states.visible)

	React.useEffect(function()
		local flag = false
		if props.isVisible == false then
			fn(states.hidden, {
				onAnimationComplete = function(p)
					if not flag and p == true and props.onHideComplete then
						props.onHideComplete()
					end
				end,
			})
		else
			fn(states.visible)
		end
		return function()
			flag = true
		end
	end, { props.isVisible, props.onHideComplete })

	local state, setState = React.useBinding(0)
	local width = state:map(function(value)
		return computeSpan(value, scale, Constants.PROGRESS_BAR_MARGIN, Constants.PROGRESS_BAR_MAX_WIDTH)
	end)
	local size = React.joinBindings({
		width = width,
		barScale = motion.barScale,
	}):map(function(value)
		return UDim2.fromOffset(value.width * value.barScale, 0)
	end)

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	return React.createElement(View, {
		tag = "size-full col align-x-center align-y-center bg-surface-0",
		GroupTransparency = motion.groupTransparency,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, {
		ProgressBarContainer = React.createElement(View, {
			tag = "auto-y",
			Size = size,
		}, {
			ProgressBar = React.createElement(Progress, {
				shape = ProgressShape.Bar,
				testId = "progress-loading-assets-bar",
			}),
		}),
	})
end

return React.memo(ProgressLoadingAssets)