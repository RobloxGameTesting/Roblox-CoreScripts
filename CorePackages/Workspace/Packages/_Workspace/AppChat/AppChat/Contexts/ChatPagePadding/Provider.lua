local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)

local Context = require(script.Parent.Context)

local function ChatPagePaddingProvider(props)
	return React.createElement(Context.Provider, {
		value = Cryo.Dictionary.join({
			top = 0,
			right = 12,
			bottom = 0,
			left = 12,
		}, props.value),
	}, props.children)
end

return ChatPagePaddingProvider