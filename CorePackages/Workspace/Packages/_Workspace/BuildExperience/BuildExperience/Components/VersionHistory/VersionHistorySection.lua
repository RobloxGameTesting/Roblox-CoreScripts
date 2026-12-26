local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Text = Foundation.Text
local View = Foundation.View

local function VersionHistorySection(props)
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col gap-large size-full-0 auto-y",
	}, {
		Heading = React.createElement(Text, {
			LayoutOrder = 1,
			Text = props.title,
			tag = "size-full-0 auto-y text-heading-small text-wrap text-align-x-left content-emphasis",
			testId = if props.testId then `{props.testId}-heading` else nil,
		}),
		Content = React.createElement(View, {
			LayoutOrder = 2,
			tag = "col gap-medium size-full-0 auto-y",
			testId = if props.testId then `{props.testId}-content` else nil,
		}, props.children),
	})
end

return VersionHistorySection