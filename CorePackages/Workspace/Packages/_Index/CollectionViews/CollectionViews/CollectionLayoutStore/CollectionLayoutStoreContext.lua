local CollectionViews = script:FindFirstAncestor("CollectionViews")
local parent = CollectionViews.Parent
local React = require(parent.React)

local CollectionViewTypes = require(CollectionViews.CollectionViewTypes)

return React.createContext(nil)