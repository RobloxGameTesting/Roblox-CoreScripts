local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local React = require(parent.React)

local Icon = BuilderIcons.Icon

local Button = require(Foundation.Components.Button)
local ComponentsIcon = require(Foundation.Components.Icon)
local IconSize = require(Foundation.Enums.IconSize)
local Text = require(Foundation.Components.Text)
local View = require(Foundation.Components.View)

local Translator = require(Foundation.Utility.Localization.Translator)
local Types = require(Foundation.Components.Types)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local v = {
	icon = {
		name = "icons/status/oof_xlarge",
		size = IconSize.Large,
	},
	text = Translator:FormatByKey("CommonUI.Controls.NoResultsFound"),
	button = {
		icon = Icon.TwoArrowsSpinClockwise,
		text = Translator:FormatByKey("CommonUI.Controls.Action.Refresh"),
		onActivated = nil,
	},
	testId = "--foundation-empty",
}

local function Empty(p, ref)
	local result = withDefaults(p, v)
	local tokens = useTokens()

	return React.createElement(
		View,
		withCommonProps(result, {
			tag = "col align-x-center align-y-center gap-small size-full auto-xy",
			ref = ref,
		}),
		{
			Icon = React.createElement(ComponentsIcon, {
				name = result.icon.name,
				size = result.icon.size,
				style = tokens.Color.Content.Default,
				LayoutOrder = 1,
			}),
			Text = React.createElement(Text, {
				Text = result.text,
				LayoutOrder = 2,
				tag = "size-full-0 auto-y text-body-large text-wrap text-align-x-center content-default",
				testId = `{result.testId}--text`,
			}),
			Button = if result.button and result.button.onActivated
				then React.createElement(Button, {
					text = result.button.text,
					icon = result.button.icon,
					onActivated = result.button.onActivated,
					LayoutOrder = 3,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(Empty))