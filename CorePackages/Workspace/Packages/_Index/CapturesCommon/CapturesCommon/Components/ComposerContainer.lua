local Package = script.Parent.Parent
local parent = Package.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Icon = Foundation.Icon
local View = Foundation.View

local useCallback = React.useCallback
local useScreenSize = require(Package.Hooks.useScreenSize)
local useState = React.useState
local useTokens = Foundation.Hooks.useTokens

local CaptureItem = require(Package.Components.CaptureItem)
local Types = require(Package.Types)

local vector2 = Vector2.new(700, 500)

local function ComposerContainer(props)
	local tokens = useTokens()

	local screenSize = useScreenSize()
	local state, setState = useState(screenSize)

	local onAbsoluteSizeChanged = useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
		props.onAbsoluteSizeChangedCallback(guiObject)
	end, { props.onAbsoluteSizeChangedCallback })

	local y = screenSize.Y
	local x = screenSize.X
	local v = props.enableLargeScreenMode and state.X > vector2.X and state.Y > vector2.Y
	local flag = y < x
	local v2 = if props.children == nil then 1 else 0.6

	return React.createElement(View, {
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		tag = "size-full-full bg-over-media-0",
	}, {
		ComposerScreenContainer = React.createElement(View, {
			Size = if v
				then UDim2.fromOffset(
					math.min(state.X, vector2.X),
					math.min(state.Y, vector2.Y)
				)
				else UDim2.fromScale(1, 1),
			stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
			tag = {
				["anchor-center-center bg-surface-200 position-center-center"] = true,
				["radius-large"] = v,
			},
		}, {
			ComposerContainer = React.createElement(View, {
				tag = {
					["anchor-center-center bg-action-subtle position-center-center size-full-full"] = true,
					["padding-right-large"] = v,
				},
			}, {
				BackButtonContainer = React.createElement(
					View,
					{ tag = "auto-xy bg-action-subtle", ZIndex = 2 },
					{
						Padding = React.createElement("UIPadding", {
							PaddingBottom = UDim.new(0, tokens.Padding.Large),
							PaddingLeft = UDim.new(0, tokens.Padding.XXLarge),
							PaddingRight = UDim.new(0, tokens.Padding.Large),
							PaddingTop = UDim.new(0, tokens.Padding.XXLarge),
						}),

						BackButton = React.createElement(View, {
							onActivated = props.onCloseCallback,
							tag = {
								["auto-xy bg-over-media-300 padding-medium radius-circle"] = true,
							},
						}, {
							BackIcon = React.createElement(Icon, {
								AnchorPoint = Vector2.new(0.5, 0.5),
								IconSize = Foundation.Enums.IconSize.Small,
								name = v and "icons/navigation/close" or "icons/actions/cycleLeft",
								Position = UDim2.fromScale(0.5, 0.5),
								style = tokens.Color.ActionEmphasis.Foreground,
								ZIndex = 2,
							}),
						}),
					}
				),

				CaptureContainer = React.createElement(View, {
					Size = if flag
						then UDim2.new(v2, if v then tokens.Padding.Large else 0, 1, 0)
						else UDim2.fromScale(1, v2),
					tag = {
						["bg-surface-100 clip"] = true,
						["padding-right-large"] = v and props.children ~= nil,
						["radius-large"] = v,
					},
					ZIndex = 1,
				}, {
					CapturePreviewFrame = React.createElement(
						View,
						{
							LayoutOrder = 2,
							tag = "anchor-center-center bg-action-subtle position-center-center size-full-full",
						},
						{
							CapturePreview = React.createElement(CaptureItem, {
								capture = props.capture,
								isVideoPlaying = true,
								onActivated = function() end,
								scaleType = Enum.ScaleType.Fit,
							}),
						}
					),
				}),

				ComposerBody = props.children,
			}),
		}),
	})
end

return ComposerContainer