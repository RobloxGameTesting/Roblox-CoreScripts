local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local PromptsHandler = require(script.Parent.PromptsHandler).PromptsHandler
local PromptsEntryPoint = require(script.Parent.PromptsEntryPoint)
local PromptStyle = require(script.Parent.PromptStyle)

local FFlagPromptsEdpOpenReplaceOnFetch = SharedFlags.FFlagPromptsEdpOpenReplaceOnFetch

local function StreamPromptsHandler(props)
	if props.clientAttributes == nil then
		return nil
	end

	return React.createElement(PromptsHandler, {
		entryPoint = PromptsEntryPoint.NotificationStreamOpen,
		promptStyle = PromptStyle.InlineBanner,
		clientAttributes = props.clientAttributes,
		bottomPadding = props.bottomPadding,
		replaceOnFetch = if FFlagPromptsEdpOpenReplaceOnFetch then true else nil,
	})
end

return StreamPromptsHandler