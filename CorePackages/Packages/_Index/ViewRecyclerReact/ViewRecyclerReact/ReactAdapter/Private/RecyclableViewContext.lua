local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")

local React = require(ViewRecyclerReact.Parent.React)
local Signals = require(ViewRecyclerReact.Parent.Signals)

return React.createContext(false)