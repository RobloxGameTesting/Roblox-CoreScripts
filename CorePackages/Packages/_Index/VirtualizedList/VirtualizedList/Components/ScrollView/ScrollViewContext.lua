local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local LuauPolyfill = require(parent2.LuauPolyfill)
local Object = LuauPolyfill.Object

local React = require(parent2.React)

local ScrollViewContext = {}

local context = React.createContext(nil)
if _G.__DEV__ then
	context.displayName = "ScrollViewContext"
end
ScrollViewContext.default = context

local horizontal = Object.freeze({ horizontal = true })
ScrollViewContext.HORIZONTAL = horizontal

local vertical = Object.freeze({ horizontal = false })
ScrollViewContext.VERTICAL = vertical

return ScrollViewContext