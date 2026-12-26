local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local FillBehavior = require(Foundation.Enums.FillBehavior)
local InputSize = require(Foundation.Enums.InputSize)
local OverflowScrollContainer = require(Foundation.Components.OverflowScrollContainer)
local StepperStepState = require(Foundation.Enums.StepperStepState)

local StepItem = require(script.Parent.StepItem)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useAnimatedHighlight = require(Foundation.Utility.useAnimatedHighlight)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	fillBehavior = FillBehavior.Fill,
	size = InputSize.Medium,
	testId = "--foundation-stepper",
	ZIndex = 1,
}

local function getStepState(layoutOrder: number, index: number, flag: boolean) -- 1 equivalent call inferred from this helper
	if flag then
		return StepperStepState.Current
	elseif layoutOrder < index then
		return StepperStepState.Complete
	end

	return StepperStepState.Incomplete
end

local function Stepper(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	local activeStepId = result.activeStepId or Dash.get(result, { "steps", 1, "id" })
	local index = Dash.findIndex(result.steps, function(step)
		return step.id == activeStepId
	end) or 1

	local isFill = result.fillBehavior == FillBehavior.Fill

	local ref2 = React.useRef(nil)

	local ref3 = React.useRef({})
	local current = React.useMemo(function()
		local current = ref3.current
		for _, step in result.steps do
			if not current[step.id] then
				current[step.id] = React.createRef()
			end
		end
		return current
	end, { result.steps })

	local animatedHighlight = useAnimatedHighlight(activeStepId, ref or ref2, current, result.size, result.fillBehavior)

	local state, setState = React.useBinding(0)
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize.X)
	end, {})

	local standard = tokens.Stroke.Standard

	local children = {}
	for layoutOrder, step in ipairs(result.steps) do
		local stepState = getStepState(layoutOrder, index, activeStepId == step.id) -- inferred equivalent call

		children[`Step{step.id}`] = React.createElement(StepItem, {
			step = step,
			index = layoutOrder,
			stepState = stepState,
			size = result.size,
			fillBehavior = result.fillBehavior,
			LayoutOrder = layoutOrder,
			testId = `{result.testId}--step-{step.id}`,
			ref = current[step.id],
		})
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = "size-full-0 auto-y no-clip",
			sizeConstraint = if not isFill
				then {
					MaxSize = state:map(function(x: number)
						return Vector2.new(x, math.huge)
					end),
				}
				else nil,
		}),
		{
			Stepper = React.createElement(View, {
				ref = ref or ref2,
				tag = "col size-full-0 auto-y",
				ZIndex = result.ZIndex,
				testId = `{result.testId}--container`,
			}, {
				ScrollContainer = React.createElement(OverflowScrollContainer, {
					LayoutOrder = 1,
					size = result.size,
					scrimBottomInset = standard,
					testId = `{result.testId}--scroll-container`,
				}, {
					StepList = React.createElement(View, {
						onAbsoluteSizeChanged = onAbsoluteSizeChanged,
						tag = {
							["row flex-y-fill auto-xy"] = true,
							["size-full-0"] = isFill,
						},
						testId = `{result.testId}--list`,
					}, children),
				}),
				Border = React.createElement(View, {
					LayoutOrder = 2,
					tag = "position-bottom-left anchor-bottom-left",
					Size = UDim2.new(1, 0, 0, tokens.Stroke.Standard),
					backgroundStyle = tokens.Color.Stroke.Default,
					testId = `{result.testId}--border`,
				}),
			}),
			AnimatedBorder = React.createElement(View, {
				LayoutOrder = 0,
				ZIndex = result.ZIndex + 1,
				tag = "anchor-bottom-left bg-system-contrast",
				Size = animatedHighlight.highlightWidth:map(function(xOffset)
					return UDim2.fromOffset(xOffset, standard)
				end),
				Position = React.joinBindings({
					animatedHighlight.highlightPosition,
					animatedHighlight.activeItemHeight,
				}):map(function(offsets): UDim2
					local offset, offset2 = offsets[1], offsets[2]
					return UDim2.fromOffset(offset, offset2)
				end),
				testId = `{result.testId}--animated-border`,
			}),
		}
	)
end

return React.memo(React.forwardRef(Stepper))