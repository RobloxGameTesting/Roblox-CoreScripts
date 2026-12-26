local AppShortcutBar = script:FindFirstAncestor("AppShortcutBar")
local parent = AppShortcutBar.Parent
local useTokens = require(parent.Foundation).Hooks.useTokens

local function useAppShortcutBarHeight()
	local tokens = useTokens()
	return tokens.Size.Size_1200
end

return useAppShortcutBarHeight