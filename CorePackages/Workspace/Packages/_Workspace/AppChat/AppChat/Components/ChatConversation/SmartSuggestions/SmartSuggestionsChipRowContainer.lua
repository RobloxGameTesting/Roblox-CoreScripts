local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)

local Types = require(script.Parent.Types)
local SmartSuggestionsChipRow = require(script.Parent.SmartSuggestionsChipRow)
local useSmartSuggestions = require(script.Parent.useSmartSuggestions)

local function SmartSuggestionsChipRowContainer(props)
	local smartSuggestions = useSmartSuggestions(props.conversationId, props.sendMessage, props.sendGameLinkChatMessage)
	local suggestions = props.suggestions or smartSuggestions.suggestions

	if #suggestions == 0 or smartSuggestions.areSuggestionsDismissed then
		return nil
	end

	return React.createElement(SmartSuggestionsChipRow, {
		LayoutOrder = props.LayoutOrder,
		suggestions = suggestions,
		onActivated = smartSuggestions.onActivated,
	})
end

return React.memo(SmartSuggestionsChipRowContainer)