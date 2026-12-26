local UserInputService = game:GetService("UserInputService")

local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local FFlagAmpV2WizardCodeInputAspectRatio = require(AmpV2Wizard.FFlagAmpV2WizardCodeInputAspectRatio)

local function noop(_: string) end

local function CodeInput(props)
	local text = props.value
	local onChanged = props.onChanged
	local onComplete = props.onComplete or noop
	local isMasked = props.isMasked
	local length = props.length or 6
	local tokens = useTokens()

	local state, setState = React.useState(false)
	local ref = React.useRef(nil)
	local ref2 = React.useRef("")

	local state2
	local callback
	if FFlagAmpV2WizardCodeInputAspectRatio then
		local setState2
		state2, setState2 = React.useBinding(64)
		callback = React.useCallback(function(guiObject)
			setState2(math.round(guiObject.AbsoluteSize.X * (4 / 3)))
		end, {})
	end

	local callback2 = React.useCallback(function()
		local current = ref.current
		if current == nil then
			return
		end

		if UserInputService.OnScreenKeyboardVisible and UserInputService:GetFocusedTextBox() == current then
			return
		end

		current:ReleaseFocus()
		task.defer(function()
			local current = ref.current
			if current ~= nil then
				current:CaptureFocus()
			end
		end)
	end, {})

	local releaseFocus = React.useCallback(function()
		local current = ref.current
		if current ~= nil then
			current:ReleaseFocus()
		end
	end, {})

	React.useImperativeHandle(props.controlRef, function()
		return {
			focus = callback2,
			releaseFocus = releaseFocus,
		}
	end, { callback2, releaseFocus })

	React.useEffect(function()
		callback2()
	end, { callback2 })

	local callback3 = React.useCallback(function(textBox)
		local text = textBox.Text:gsub("%D", "")
		if #text > length then
			text = text:sub(1, length)
		end

		if textBox.Text ~= text then
			textBox.Text = text
		end

		if text == ref2.current then
			return
		end
		ref2.current = text

		onChanged(text)

		if #text == length then
			textBox:ReleaseFocus()
			onComplete(text)
		end
	end, { onChanged, onComplete, length })

	local children = {}
	for i = 1, length do
		local text2 = text:sub(i, i)
		local flag = text2 ~= ""
		local v = state and i == #text + 1

		children[`Box_{i}`] = React.createElement(
			View,
			{
				tag = "col align-x-center align-y-center gap-small size-0-full padding-small radius-medium bg-shift-200",
				flexItem = { FlexMode = Enum.UIFlexMode.Fill },
				onAbsoluteSizeChanged = if FFlagAmpV2WizardCodeInputAspectRatio and i == 1 then callback else nil,

				LayoutOrder = i,
				onActivated = callback2,
				stroke = if v
					then {
						Color = tokens.Color.System.Emphasis.Color3,
						Transparency = tokens.Color.System.Emphasis.Transparency,
						Thickness = tokens.Stroke.Thick,
					}
					else nil,
				testId = "code-input-box",
			},
			{
				Digit = if flag and not isMasked
					then React.createElement(Text, {
						Text = text2,
						tag = "auto-xy text-title-large content-emphasis",
					})
					else nil,

				Dot = if flag and isMasked
					then React.createElement(View, {
						tag = "radius-circle",
						Size = UDim2.fromOffset(8, 8),
						backgroundStyle = tokens.Color.Content.Emphasis,
					})
					else nil,
			}
		)
	end

	return React.createElement(View, {
		tag = "size-full-0",
		Size = if FFlagAmpV2WizardCodeInputAspectRatio and state2 ~= nil
			then state2:map(function(yOffset: number)
				return UDim2.new(1, 0, 0, yOffset)
			end)
			else UDim2.new(1, 0, 0, 64),
		LayoutOrder = props.LayoutOrder,
	}, {
		Boxes = React.createElement(
			View,
			{ tag = "row gap-medium size-full" },
			children
		),
		HiddenInput = React.createElement("TextBox", {
			Size = UDim2.fromOffset(1, 1),
			BackgroundTransparency = 1,
			TextTransparency = 1,
			TextSize = 1,
			Text = text,
			ClearTextOnFocus = false,
			ManualFocusRelease = true,
			OverlayNativeInput = true,
			TextInputType = Enum.TextInputType.Number,
			ref = ref,
			[React.Change.Text] = callback3,
			[React.Event.Focused] = function()
				setState(true)
			end,
			[React.Event.FocusLost] = function()
				setState(false)
			end,
		}),
	})
end

return CodeInput