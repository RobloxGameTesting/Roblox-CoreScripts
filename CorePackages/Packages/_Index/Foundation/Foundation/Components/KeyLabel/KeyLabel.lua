local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local userInputService = require(Foundation.Utility.Wrappers).Services.UserInputService

local React = require(parent.React)
local ReactOtter = require(parent.ReactOtter)
local ReactUtils = require(parent.ReactUtils)

local getVisualForKey = require(script.Parent.getVisualForKey)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local CircularProgressBar = require(Foundation.Components.CircularProgressBar)
local Image = require(Foundation.Components.Image)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)

local EventConnection = ReactUtils.EventConnection

local options = {
	holdTime = 1,
	resetTime = 0.5,
}

local v = { testId = "--foundation-key-label" }

local rect = Rect.new(Vector2.new(10, 9), Vector2.new(25, 25))

local function KeyLabel(p, ref)
	local result = withDefaults(p, v)
	local v2 = if result.holdBehavior then withDefaults(result.holdBehavior, options) else nil

	local tokens = useTokens()

	local state, setState = React.useState(nil)
	local progress
	local fn
	progress, fn = ReactOtter.useAnimatedBinding(0, function(p: number)
		if v2 and p == 1 and state then
			fn(ReactOtter.ease(0, {
				duration = v2.resetTime,
				easingStyle = Enum.EasingStyle.Linear,
			}))
			setState(nil)
			v2.onEndHold(true)
		end
	end)

	local visual = getVisualForKey(result.keyCode)

	local isImage = visual.keyVisualType == "Image"
	return React.createElement(
		View,
		withCommonProps(result, {
			Size = result.Size,
			ref = ref,
		}),
		{
			Image = React.createElement(
				Image,
				{
					Image = if isImage then visual.key else "icons/controls/keys/key_single",
					Size = visual.size,
					ScaleType = if not isImage then Enum.ScaleType.Slice else nil,
					imageStyle = if state then tokens.Color.Content.Emphasis else tokens.Color.Content.Muted,
					slice = if not isImage then { center = rect } else nil,
					tag = "position-center-center anchor-center-center",
				},
				{
					CustomPadding = if not isImage
						then React.createElement("UIPadding", { PaddingBottom = UDim.new(0, 3) })
						else nil,

					Text = if not isImage
						then React.createElement(Text, {
							Text = visual.key,
							textStyle = if state then tokens.Color.Content.Emphasis else tokens.Color.Content.Muted,
							tag = "size-full-full auto-xy text-body-medium text-align-x-center",
						})
						else nil,
				}
			),

			Indicator = if v2 and v2.holdTime > 0
				then React.createElement(CircularProgressBar, {
					progress = progress,
					tag = "size-full-full",
					testId = `{result.testId}--indicator`,
				}, {})
				else nil,

			InputBeganConnection = if v2
				then React.createElement(EventConnection, {
					event = userInputService.InputBegan,
					callback = function(input)
						if state then
							return
						end

						if input.KeyCode == result.keyCode then
							if v2.onBeginHold then
								v2.onBeginHold()
							end
							if v2.holdTime == 0 then
								v2.onEndHold(true)
								return
							end
							setState(input)
							fn(ReactOtter.ease(1, {
								duration = (1 - progress:getValue()) * v2.holdTime,
								easingStyle = Enum.EasingStyle.Linear,
							}))
						end
					end,
				})
				else nil,

			InputEndedConnection = if v2
				then React.createElement(EventConnection, {
					event = userInputService.InputEnded,
					callback = function(p)
						if p == state then
							if v2.onEndHold then
								v2.onEndHold(false)
							end
							setState(nil)
							fn(ReactOtter.ease(0, {
								duration = progress:getValue() * v2.resetTime,
								easingStyle = Enum.EasingStyle.Linear,
							}))
						end
					end,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(KeyLabel))