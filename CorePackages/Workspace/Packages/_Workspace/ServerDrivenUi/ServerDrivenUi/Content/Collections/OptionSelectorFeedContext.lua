local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local React = require(ServerDrivenUi.Parent.React)

local useOptionSelectorRow = require(script.Parent.useOptionSelectorRow)

return React.createContext(nil)