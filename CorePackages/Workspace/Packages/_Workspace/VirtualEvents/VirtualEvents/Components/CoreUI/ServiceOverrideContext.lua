local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local SocialService = game:GetService("SocialService")

local React = require(parent2.React)

return React.createContext({ socialService = SocialService })