local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)

return React.createContext(nil)