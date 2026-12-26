local function shouldNavigateTabs(data)
	if not data.isTabBarVisible or data.tabCount <= 1 then
		return false
	end

	return data.isChatFocused
end

return shouldNavigateTabs