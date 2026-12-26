local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local ChatCardEmphasisContext = require(script.Parent.ChatCardEmphasisContext)
local createChatCardEmphasisStore = require(script.Parent.createChatCardEmphasisStore)

local function ChatCardEmphasisProvider(props)
	local value = React.useMemo(createChatCardEmphasisStore, {})

	return React.createElement(ChatCardEmphasisContext.Provider, { value = value }, props.children)
end

return ChatCardEmphasisProvider