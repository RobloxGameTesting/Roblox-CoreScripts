local NavigationSymbol = require(script.Parent.Parent.Parent.NavigationSymbol)

local default = NavigationSymbol("DEFAULT")
local modal = NavigationSymbol("MODAL")
local overlay = NavigationSymbol("OVERLAY")

return {
	Default = default,
	Modal = modal,
	Overlay = overlay,
}