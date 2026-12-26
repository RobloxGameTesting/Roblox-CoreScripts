local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Roact = require(parent.Roact)

return Roact.createContext({ isSpatialUIEnabled = false })