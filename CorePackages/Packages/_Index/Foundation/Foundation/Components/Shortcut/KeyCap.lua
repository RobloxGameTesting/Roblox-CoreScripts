local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Icon = require(Foundation.Components.Icon)
local Text = require(Foundation.Components.Text)
local View = require(Foundation.Components.View)

local InputPlatform = require(Foundation.Enums.InputPlatform)

local keyDisplay = require(script.Parent.keyDisplay)
local useShortcutVariants = require(script.Parent.useShortcutVariants)

local function KeyCap(props)
	local variantProps = props.variantProps
	local key = keyDisplay.resolveKey(props.keyCode, props.platform)
	if key == nil then
		return nil
	end

	if key.kind == "GamepadIcon" then
		return React.createElement(View, {
			tag = variantProps.capless.tag,
			LayoutOrder = props.LayoutOrder,
			testId = props.testId,
		}, {
			Content = React.createElement(Icon, {
				name = key.icon,
				size = variantProps.gamepadIcon.size,
				style = variantProps.gamepadIcon.style,
				testId = `{props.testId}--icon`,
			}),
		})
	end

	local flag = key.kind == "Text" and (utf8.len(key.text) or 0) > 1

	return React.createElement(View, {
		tag = variantProps.cap.tag,

		padding = if flag
			then {
				left = UDim.new(0, variantProps.capWide.padding),
				right = UDim.new(0, variantProps.capWide.padding),
			}
			else nil,

		LayoutOrder = props.LayoutOrder,
		testId = props.testId,
	}, {
		Content = if key.kind == "Icon"
			then React.createElement(Icon, {
				name = key.icon,
				size = variantProps.icon.size,
				style = variantProps.icon.style,
				testId = `{props.testId}--icon`,
			})
			else React.createElement(Text, {
				Text = key.text,
				tag = variantProps.text.tag,
				testId = `{props.testId}--text`,
			}),
	})
end

return KeyCap