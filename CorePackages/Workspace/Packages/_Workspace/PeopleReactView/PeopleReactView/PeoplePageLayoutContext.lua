local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local React = require(PeopleReactView.Parent.React)

local context = React.createContext({ isCompact = false })

return context