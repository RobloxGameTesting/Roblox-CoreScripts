local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local LeaderboardStore = require(parent2.LeaderboardStore)

local context = React.createContext(nil)

return context