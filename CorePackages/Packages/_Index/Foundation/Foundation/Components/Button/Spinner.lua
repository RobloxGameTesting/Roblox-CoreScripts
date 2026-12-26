local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)
local isPluginSecurity = require(Foundation.Utility.isPluginSecurity)

local Motion = require(parent.Motion)
local useMotion = Motion.useMotion
local usePresence = Motion.usePresence

local useSpinnerMotionStates = require(script.Parent.useSpinnerMotionStates)

local Flags = require(Foundation.Utility.Flags)
local Image = require(Foundation.Components.Image)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useRotation = require(Foundation.Utility.useRotation)
local withDefaults = require(Foundation.Utility.withDefaults)

local function IconSpinner(props)
	local rotation = useRotation(2)

	return React.createElement(Image, {
		Image = "icons/status/loading_large",
		imageStyle = props.style,
		Rotation = rotation,
		tag = "position-center-center anchor-center-center size-full-full",
		testId = props.testId,
	}, {
		UIScale = React.createElement("UIScale", { Scale = props.scale }),
	})
end

local controlPoints = {
	Path2DControlPoint.new(UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.25), UDim2.fromScale(0, -0.25)),
	Path2DControlPoint.new(UDim2.fromScale(0.5, 0), UDim2.fromScale(0.25, 0), UDim2.fromScale(-0.25, 0)),
	Path2DControlPoint.new(UDim2.fromScale(0, 0.5), UDim2.fromScale(0, -0.33), UDim2.fromScale(0, 0.33)),
	Path2DControlPoint.new(UDim2.fromScale(0.5, 1), UDim2.fromScale(-0.25, 0), UDim2.fromScale(0.25, 0)),
}

local function Path2DSpinner(props)
	local ref = React.useRef(nil)
	local rotation = useRotation(2)

	React.useEffect(function()
		local current = ref.current
		if current ~= nil then
			current:SetControlPoints(controlPoints)
		end
	end, {})

	return React.createElement(View, {
		tag = "position-center-center anchor-center-center size-full",
		Rotation = rotation,
		testId = props.testId,
	}, {
		Circle = React.createElement("Path2D", {
			ref = ref,
			Closed = false,
			Color3 = props.style:map(function(value)
				return value.Color3
			end),
			Transparency = if isPluginSecurity()
				then props.style:map(function(value)
					return value.Transparency
				end)
				else nil,

			Thickness = props.Thickness,
		}),
		UIScale = React.createElement("UIScale", { Scale = props.scale }),
	})
end

local v = { style = {} }

local function Spinner(p, ref)
	local result = withDefaults(p, v)

	local spinnerMotionStates = useSpinnerMotionStates()
	local motion, fn = useMotion(spinnerMotionStates.Default)
	local presence = usePresence()

	React.useEffect(function()
		if presence.isPresent then
			fn(spinnerMotionStates.Loading)
		else
			fn(spinnerMotionStates.Default, { onAnimationComplete = presence.onExitComplete })
		end
	end, { presence.isPresent })

	return React.createElement(View, {
		tag = "position-center-center anchor-center-center",
		Size = result.Size,
		ref = ref,
	}, {
		Spinner = React.createElement(if Flags.FoundationUsePath2DSpinner then Path2DSpinner else IconSpinner, {
			scale = motion.scale,
			style = React.joinBindings({
				style = result.style,
				transparency = motion.transparency,
			}):map(function(value)
				return {
					Color3 = value.style.Color3,
					Transparency = value.style.Transparency + value.transparency / 2,
				}
			end),
			Thickness = math.max(math.floor(result.Size.X.Offset / 8), 1),
			testId = result.testId,
		}),
	})
end

return React.memo(React.forwardRef(Spinner))