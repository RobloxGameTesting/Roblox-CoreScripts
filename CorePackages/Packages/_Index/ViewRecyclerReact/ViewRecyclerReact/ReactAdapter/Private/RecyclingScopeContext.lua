local ViewRecyclerReact = script:FindFirstAncestor("ViewRecyclerReact")
local ViewRecycler = require(ViewRecyclerReact.Parent.ViewRecycler)
local React = require(ViewRecyclerReact.Parent.React)

local RecyclingRoot = require(script.Parent.RecyclingRoot)

return React.createContext(nil)