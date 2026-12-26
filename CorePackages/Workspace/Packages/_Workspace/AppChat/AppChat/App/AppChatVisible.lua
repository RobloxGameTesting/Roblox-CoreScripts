local bindableEvent = Instance.new("BindableEvent")

local function setAppChatVisible(appChatVisible: boolean)
	bindableEvent:Fire(appChatVisible)
end

return {
	BindableEvent = bindableEvent,
	setAppChatVisible = setAppChatVisible,
}