local isEnabled = false

local ChatTextAreaDebug = {}

function ChatTextAreaDebug.setEnabled(enabled: boolean)
	isEnabled = enabled
end

function ChatTextAreaDebug.isEnabled()
	return isEnabled
end

function ChatTextAreaDebug.log(p: string, p2: string?)
	if not isEnabled then
		return
	end
	if p2 then
		print(`[ChatTextArea] {p} | {p2}`)
	else
		print(`[ChatTextArea] {p}`)
	end
end

return ChatTextAreaDebug