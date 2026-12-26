local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Text = Foundation.Text

local function HeaderText(props)
	return React.createElement(Text, {
		Text = props.text,
		tag = "fill auto-y text-heading-medium text-align-x-left text-truncate-end content-emphasis",
		LayoutOrder = props.LayoutOrder,
		testId = "build-header-text",
	})
end

return HeaderText