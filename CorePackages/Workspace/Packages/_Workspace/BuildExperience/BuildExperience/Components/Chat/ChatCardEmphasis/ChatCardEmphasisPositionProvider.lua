local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local ChatCardEmphasisPositionContext = require(script.Parent.ChatCardEmphasisPositionContext)

local function ChatCardEmphasisPositionProvider(props)
	local chatCardEmphasisPosition = React.useContext(ChatCardEmphasisPositionContext)
	local value = React.useMemo(function()
		return {
			messageOrder = props.messageOrder
				or (if chatCardEmphasisPosition then chatCardEmphasisPosition.messageOrder else 0),
			segmentOrder = props.segmentOrder
				or (if chatCardEmphasisPosition then chatCardEmphasisPosition.segmentOrder else 0),
			childOrder = props.childOrder or 0,
		}
	end, { chatCardEmphasisPosition, props.messageOrder, props.segmentOrder, props.childOrder })

	return React.createElement(ChatCardEmphasisPositionContext.Provider, { value = value }, props.children)
end

return ChatCardEmphasisPositionProvider