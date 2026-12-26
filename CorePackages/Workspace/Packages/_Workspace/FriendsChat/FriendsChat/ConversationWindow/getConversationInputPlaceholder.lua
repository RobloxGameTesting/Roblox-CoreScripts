local function getConversationInputPlaceholder(input, p, callback, object)
	if input.isTouch then
		return callback("CoreScripts.TextChat.InputBar.Hint.Touch")
	end
	return callback("CoreScripts.TextChat.InputBar.Hint.MouseKeyboard", {
		KEY = object:GetStringForKeyCode(p),
	})
end

return getConversationInputPlaceholder