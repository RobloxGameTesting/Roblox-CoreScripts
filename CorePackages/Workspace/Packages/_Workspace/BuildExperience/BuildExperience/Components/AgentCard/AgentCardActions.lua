local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local View = Foundation.View

local function AgentCardActions(props)
	return React.createElement(View, {
		LayoutOrder = props.layoutOrder or 3,
		tag = "row gap-small size-full-0 auto-y",
	}, props.children)
end

return AgentCardActions