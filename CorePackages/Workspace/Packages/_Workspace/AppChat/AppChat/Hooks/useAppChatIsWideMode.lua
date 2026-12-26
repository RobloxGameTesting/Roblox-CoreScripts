local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Responsive = require(parent.Responsive)
local useIsWideMode = require(parent.SocialCommon).Hooks.useIsWideMode

local FIntAppChatWideBreakpointMinHeight = require(AppChat.Flags.FIntAppChatWideBreakpointMinHeight)
local FIntAppChatWideBreakpointMinWidth = require(AppChat.Flags.FIntAppChatWideBreakpointMinWidth)

return function(flag: boolean)
	local isWideMode = useIsWideMode()
	local orientation = Responsive.useOrientation()
	local isWide = Responsive.useResponsive({
		{
			Key = "wide",
			minWidth = FIntAppChatWideBreakpointMinWidth,
			minHeight = FIntAppChatWideBreakpointMinHeight,
		},
	}) == "wide"
	if not flag then
		return isWideMode
	end

	local flag2 = true
	if orientation == Responsive.Keys.Portrait or not isWide then
		flag2 = false
	end

	return flag2
end