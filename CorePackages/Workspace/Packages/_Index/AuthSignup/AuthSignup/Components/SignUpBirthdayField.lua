local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local formatBoldRichText = require(parent.AuthCommon).Utils.formatBoldRichText

local View = Foundation.View
local Text = Foundation.Text
local Icon = Foundation.Icon
local InputLabel = Foundation.InputLabel
local InputLabelSize = Foundation.Enums.InputLabelSize
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local function SignUpBirthdayField(props)
	local tokens = useTokens()
	local contentemphasis = props.text ~= nil and props.text ~= ""

	return React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y",
		LayoutOrder = props.LayoutOrder,
		ref = props.containerRef,
	}, {
		Label = React.createElement(InputLabel, {
			Text = if props.isLabelBold then formatBoldRichText(props.label) else props.label,
			RichText = props.isLabelBold,
			isRequired = true,
			size = InputLabelSize.Medium,
			LayoutOrder = 1,
		}),

		Field = React.createElement(View, {
			tag = {
				["row align-y-center gap-small size-full-1200 padding-x-medium stroke-standard radius-medium"] = true,
				["stroke-system-emphasis"] = props.isFocused == true,
				["stroke-emphasis"] = props.isFocused ~= true,
			},
			onActivated = props.onActivated,
			ref = props.buttonRef,
			LayoutOrder = 2,
			testId = "--auth-signup-birthday-field",
		}, {
			Text = React.createElement(Text, {
				Text = if contentemphasis then props.text else props.placeholder,
				tag = {
					["grow auto-xy text-body-large text-align-x-left"] = true,
					["content-emphasis"] = contentemphasis,
					["content-default"] = not contentemphasis,
				},
				LayoutOrder = 1,
			}),
			CalendarIcon = React.createElement(Icon, {
				name = IconName.Calendar,
				size = IconSize.Large,
				style = tokens.Color.Content.Emphasis,
				LayoutOrder = 2,
			}),
		}),
	})
end

return SignUpBirthdayField