local TweenService = game:GetService("TweenService")

local Reactions = script:FindFirstAncestor("Reactions")
local parent = Reactions.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)

local Reaction = require(Reactions.Components.Reaction)
local ReactionSize = require(Reactions.Enums.ReactionSize)
local ReactionType = require(Reactions.Enums.ReactionType)
local abbreviateReactionCount = require(Reactions.Utils.abbreviateReactionCount)

local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local Text = Foundation.Text
local View = Foundation.View
local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens

local function easeOut(p: number)
	return TweenService:GetValue(p, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
end

local function getPopScale(x: number): number
	if x < 0.6 then
		return math.lerp(0.88, 1.08, easeOut(x / 0.6))
	end
	return math.lerp(1.08, 1, easeOut((x - 0.6) / 0.4))
end

local function getPopOpacity(x: number): number -- 1 equivalent call inferred from this helper
	if x < 0.6 then
		return math.lerp(0.55, 1, easeOut(x / 0.6))
	end
	return 1
end

local function CountText(props)
	local default = useTokens().Color.Content.Default
	local animatedBinding, fn = ReactOtter.useAnimatedBinding(if props.isAnimated then 0 else 1)

	React.useLayoutEffect(function()
		if props.isAnimated then
			fn((ReactOtter.ease(1, { duration = 0.24 })))
		end
	end, { props.isAnimated })

	return React.createElement(Text, {
		Text = props.text,
		scale = if props.isAnimated then animatedBinding:map(getPopScale) else nil,
		textStyle = if props.isAnimated
			then animatedBinding:map(function(value: number)
				return {
					Color3 = default.Color3,
					Transparency = 1 - (1 - (default.Transparency or 0)) * getPopOpacity(value), -- inferred equivalent call
				}
			end)
			else nil,
		tag = "auto-xy text-label-small content-default",
		LayoutOrder = 2,

		testId = props.testId,
	})
end

local function PoppingCount(props)
	local reducedMotion = usePreferences().reducedMotion
	local state, setState = React.useState(0)
	local ref = React.useRef(props.count)

	React.useLayoutEffect(function()
		if ref.current ~= props.count then
			ref.current = props.count
			setState(function(x: number)
				return x + 1
			end)
		end
	end, { props.count })

	return React.createElement(CountText, {
		key = tostring(state),
		text = props.localizeCount(props.count),
		isAnimated = state > 0 and not reducedMotion,
		testId = props.testId,
	})
end

local function ReactionPill(props)
	local testId = props.testId or "reaction-pill"
	local count = props.count
	if count == 0 then
		return nil
	end

	local isSelected = props.isSelected == true

	return React.createElement(View, {
		tag = {
			["row align-y-center gap-xsmall auto-xy padding-small stroke-standard radius-circle"] = true,
			["stroke-action-standard bg-shift-300"] = isSelected,
			["stroke-default bg-surface-100"] = not isSelected,
		},
		stateLayer = if isSelected then { affordance = StateLayerAffordance.None } else nil,
		onActivated = props.onActivated,
		LayoutOrder = props.layoutOrder,
		testId = testId,
	}, {
		Reaction = React.createElement(Reaction, {
			reactionType = props.reactionType,
			size = ReactionSize.XSmall,
			LayoutOrder = 1,
			testId = `{testId}--reaction`,
		}),
		Count = if count ~= nil
			then React.createElement(PoppingCount, {
				count = count,
				localizeCount = props.localizeCount or abbreviateReactionCount,
				testId = `{testId}--count`,
			})
			else nil,
	})
end

return React.memo(ReactionPill)