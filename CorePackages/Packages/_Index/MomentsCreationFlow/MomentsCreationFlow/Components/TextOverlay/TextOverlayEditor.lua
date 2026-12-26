local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local TextService = game:GetService("TextService")

local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local useBinding = React.useBinding
local useCallback = React.useCallback
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useEffectOnce = require(MomentsCreationFlow.Hooks.useEffectOnce)
local useOnScreenKeyboardHeight = require(MomentsCreationFlow.Hooks.useOnScreenKeyboardHeight)
local useRef = React.useRef
local useState = React.useState
local useTokens = Foundation.Hooks.useTokens

local Knob = Foundation.Knob
local Slider = Foundation.Slider
local View = Foundation.View

local TextOverlay = MomentsCommon.TextOverlay

local function TextOverlayEditor(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local ref = useRef(nil)
	local size, setSize = useBinding(UDim2.fromOffset(0, 0))
	local state, setState = useState(Vector2.new(0, 0))
	local onScreenKeyboardHeight = useOnScreenKeyboardHeight()

	local textOverlayEdit = props.textOverlayEdits and props.textOverlayEdits[1]

	local onActivated = useCallback(function()
		if ref.current then
			ref.current:CaptureFocus()
		end
	end, {})

	local onTextChanged = useCallback(function(guiObject)
		local result = utf8.len(guiObject.Text)
		if result ~= nil and result >= 100 then
			local result2 = utf8.offset(guiObject.Text, 101)
			guiObject.Text = string.sub(guiObject.Text, 1, result2 - 1)
		end
		props.onTextOverlayUpdated({ Dash.joinDeep(textOverlayEdit, { text = guiObject.Text }) })
	end, { textOverlayEdit, props.onTextOverlayUpdated })

	local onValueChanged = useCallback(function(fontSize: number)
		if not props.textOverlayEdits then
			return
		end

		local joined = Dash.joinDeep(textOverlayEdit, {
			textOverlayStyle = { fontSize = fontSize },
		})
		props.onTextOverlayUpdated({ joined })
	end, { props.onTextOverlayUpdated, textOverlayEdit })

	local onAbsoluteSizeChanged = useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	useEffectOnce(function()
		onActivated()
	end, ref.current ~= nil and props.textOverlayEdits ~= nil)

	React.useEffect(function()
		if not textOverlayEdit then
			return
		end

		if onScreenKeyboardHeight == 0 then
			setSize(UDim2.fromOffset(0, 0))
			return
		end

		local textSize = TextService:GetTextSize(
			"W",
			textOverlayEdit.textOverlayStyle.fontSize,
			textOverlayEdit.textOverlayStyle.font,
			Vector2.new(state.X, state.Y)
		)

		setSize(
			UDim2.fromOffset(
				math.min(textSize.X * 30, state.X / 2),
				math.min(textSize.Y * 5, state.Y / 2)
			)
		)
	end, { state, textOverlayEdit, onScreenKeyboardHeight })

	if not props.textOverlayEdits then
		return nil
	end

	return React.createElement(View, {
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		tag = "bg-over-media-0 size-full",
		ZIndex = props.zIndex or 1,
	}, {
		Controls = if onScreenKeyboardHeight == 0
			then React.createElement(
				View,
				{ tag = "auto-y anchor-bottom-center col gap-large position-bottom-center size-full-0" },
				{
					Padding = React.createElement("UIPadding", {
						PaddingTop = UDim.new(0, tokens.Padding.XLarge),
						PaddingBottom = UDim.new(0, tokens.Padding.XLarge),
						PaddingLeft = UDim.new(0, math.max(deviceInsets.left, tokens.Padding.XLarge)),
						PaddingRight = UDim.new(0, math.max(deviceInsets.right, tokens.Padding.XLarge)),
					}),

					FontSizeSlider = React.createElement(Slider, {
						knob = React.createElement(Knob, { size = Foundation.Enums.InputSize.Large }),
						knobVisibility = Foundation.Enums.Visibility.Always,
						LayoutOrder = 2,
						onValueChanged = onValueChanged,
						size = Foundation.Enums.InputSize.XSmall,
						range = NumberRange.new(10, 32),
						value = props.textOverlayEdits[1].textOverlayStyle.fontSize,
						variant = Foundation.Enums.SliderVariant.Standard,
					}),
				}
			)
			else nil,

		TextOverlay = React.createElement(TextOverlay, {
			editable = true,
			onActivated = onActivated,
			size = size,
			textOverlayEdit = Dash.joinDeep(textOverlayEdit, {
				position = UDim2.fromScale(0.5, 0.5),
				rotation = 0,
				scale = 1,
			}),
			onTextChanged = onTextChanged,
			textBoxRef = ref,
		}),
	})
end

return TextOverlayEditor