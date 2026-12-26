local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ConfigTypes = require(Package.Configs.ConfigTypes)
local Localization = require(parent.Localization)
local KeyboardAction = require(script.Parent.KeyboardAction)
local FFlagHelpPageCCL = require(Package.Flags.FFlagHelpPageCCL)

local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local useLocalization = Localization.Hooks.useLocalization

local memo = React.memo(function(p)
	local tokens = useTokens()
	local localization = useLocalization({ title = p.title })

	return React.createElement(View, {
		tag = "col align-y-center align-x-left size-full-0 auto-y padding-x-small padding-y-small",
		LayoutOrder = p.LayoutOrder,
	}, {
		React.createElement(Text, {
			tag = {
				["auto-xy text-title-small text-wrap text-align-x-left"] = FFlagHelpPageCCL,
				["auto-xy text-title-medium text-wrap text-align-x-left"] = not FFlagHelpPageCCL,
			},
			textStyle = tokens.Color.Extended.White.White_100,
			Text = localization.title,
			key = "title-text",
		}),
	})
end)

local function fn(props)
	local elements = React.useMemo(function()
		local elements = {}

		table.insert(
			elements,
			React.createElement(memo, {
				title = props.group.label,
				LayoutOrder = 0,
				key = "groupTitle-" .. props.group.id,
			})
		)

		for _, control in props.controls do
			if control.keyboardInput ~= nil then
				local element = React.createElement(KeyboardAction, {
					control = control,
					LayoutOrder = control.keyboardInput.layoutOrder,
					key = control.label .. control.keyboardInput.layoutOrder,
				})
				table.insert(elements, element)
			end
		end

		return elements
	end, { props.controls, props.group })

	return React.createElement(View, {
		tag = "col align-y-top align-x-center size-full gap-xxsmall",
		LayoutOrder = props.group.layoutOrder,
		testId = "KeyboardGroup",
	}, elements)
end

return React.memo(fn)