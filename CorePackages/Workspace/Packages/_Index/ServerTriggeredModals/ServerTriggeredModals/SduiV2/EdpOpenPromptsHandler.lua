local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local PromptsHandler = require(script.Parent.PromptsHandler).PromptsHandler
local PromptsEntryPoint = require(script.Parent.PromptsEntryPoint)

local FFlagPromptsEdpOpenReplaceOnFetch = SharedFlags.FFlagPromptsEdpOpenReplaceOnFetch

local function EdpOpenPromptsHandler(props)
	local clientAttributes = React.useMemo(function()
		if props.universeId == nil then
			return nil
		end
		return { universeId = props.universeId }
	end, { props.universeId })

	if clientAttributes == nil then
		return nil
	end

	return React.createElement(PromptsHandler, {
		entryPoint = PromptsEntryPoint.ExperienceDetailsPageOpen,
		clientAttributes = clientAttributes,
		replaceOnFetch = if FFlagPromptsEdpOpenReplaceOnFetch then true else nil,
	})
end

return EdpOpenPromptsHandler