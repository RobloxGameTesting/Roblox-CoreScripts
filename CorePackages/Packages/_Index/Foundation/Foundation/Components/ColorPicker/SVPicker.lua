local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local React = require(parent.React)

local InputSize = require(Foundation.Enums.InputSize)
local Knob = require(Foundation.Components.Knob)
local View = require(Foundation.Components.View)
local colorUtils = require(Foundation.Components.ColorPicker.colorUtils)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local Types = require(Foundation.Components.Types)

local v = { showSelectionKnob = true }

local function SVPicker(p)
	local result = withDefaults(p, v)
	local hue, saturation, value = result.hue, result.saturation, result.value
	local onChanged = result.onChanged
	local onDragStarted = result.onDragStarted
	local onDragEnded = result.onDragEnded
	local tokens = useTokens()

	local backgroundColor = hue:map(function(hue)
		return Color3.fromHSV(hue, 1, 1)
	end)

	local ref = React.useRef(nil)
	local callback = React.useCallback(function(vector2: Vector2)
		local current = ref.current
		if not current then
			return
		end

		local svFromPosition, v = colorUtils.calculateSVFromPosition(
			vector2,
			current.AbsolutePosition,
			current.AbsoluteSize
		)

		onChanged(svFromPosition, v)
	end, { onChanged })

	local callback2 = React.useCallback(function(_, vector2: Vector2)
		if onDragStarted then
			onDragStarted()
		end
		callback(vector2)
	end, { callback, onDragStarted })

	local callback3 = React.useCallback(function(_, vector2: Vector2)
		callback(vector2)
	end, { callback })

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = "size-full radius-small",
			ref = ref,
			ClipsDescendants = true,
		}),
		{
			DragDetector = React.createElement("UIDragDetector", {
				DragStyle = Enum.UIDragDetectorDragStyle.Scriptable,
				[React.Event.DragStart] = callback2,
				[React.Event.DragContinue] = callback3,
				[React.Event.DragEnd] = onDragEnded,
			}),

			Base = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = tokens.Color.Extended.White.White_100.Color3,
				ZIndex = 1,
				BorderSizePixel = 0,
			}),

			Saturation = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = backgroundColor,
				ZIndex = 2,
				BorderSizePixel = 0,
			}, {
				Gradient = React.createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}),
			}),

			Value = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = tokens.Color.Extended.Black.Black_100.Color3,
				ZIndex = 3,
				BorderSizePixel = 0,
			}, {
				Gradient = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}),
			}),
			Knob = if result.showSelectionKnob
				then React.createElement(Knob, {
					size = InputSize.Medium,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = React.joinBindings({ saturation, value }):map(function(xScales): UDim2
						local xScale, xScale2 = xScales[1], xScales[2]
						return UDim2.fromScale(xScale, 1 - xScale2)
					end),

					style = React.joinBindings({ hue, saturation, value }):map(function(list)
						local hue, saturation, value = list[1], list[2], list[3]
						return {
							Color3 = Color3.fromHSV(hue, saturation, value),
							Transparency = 0,
						}
					end),
					stroke = {
						Color = tokens.Color.System.Contrast.Color3,
						Thickness = tokens.Stroke.Thicker,
						Transparency = tokens.Color.System.Contrast.Transparency,
					},
					hasShadow = true,
					ZIndex = 4,
				})
				else nil,
		}
	)
end

return SVPicker