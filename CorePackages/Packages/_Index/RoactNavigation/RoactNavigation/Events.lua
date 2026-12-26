local NavigationSymbol = require(script.Parent.NavigationSymbol)

local willFocus = NavigationSymbol("WILL_FOCUS")
local didFocus = NavigationSymbol("DID_FOCUS")
local willBlur = NavigationSymbol("WILL_BLUR")
local didBlur = NavigationSymbol("DID_BLUR")
local action = NavigationSymbol("ACTION")
local refocus = NavigationSymbol("REFOCUS")

return {
	WillFocus = willFocus,
	DidFocus = didFocus,
	WillBlur = willBlur,
	DidBlur = didBlur,
	Action = action,
	Refocus = refocus,
}