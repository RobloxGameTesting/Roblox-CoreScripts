local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local Constants = require(InterventionShared.Utils.Constants)
local React = require(parent.React)

local context = React.createContext(Constants.InterventionPlacementType.Unknown)
return context