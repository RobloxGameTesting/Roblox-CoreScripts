local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local useNavigationFocus = require(parent.Navigation).useNavigationFocus
local useChatIsVisible = require(AppChat.Hooks.useChatIsVisible)

local function ChatLandingPrompts(p)
	local navigationFocus = useNavigationFocus()
	local chatIsVisible = useChatIsVisible()

	if not navigationFocus or not chatIsVisible then
		return nil
	end
	return p.renderPrompts()
end

return ChatLandingPrompts