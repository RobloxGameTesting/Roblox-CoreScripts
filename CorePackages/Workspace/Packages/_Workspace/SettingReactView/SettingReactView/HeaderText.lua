local parent = script.Parent
local parent2 = parent.Parent

local Foundation = require(parent2.Foundation)
local React = require(parent2.React)

local Text = Foundation.Text

local function HeaderText(props)
	return React.createElement(Text, {
		tag = "auto-xy content-emphasis text-heading-small",
		Text = props.text,
		testId = "settings-header-text",
	})
end

return React.memo(HeaderText)