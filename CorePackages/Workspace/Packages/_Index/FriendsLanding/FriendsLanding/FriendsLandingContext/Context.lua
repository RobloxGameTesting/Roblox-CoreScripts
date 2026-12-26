local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local parent = FriendsLanding.Parent
local Roact = require(parent.Roact)

local context = Roact.createContext(nil)

return context