local ProfileQRCode = script:FindFirstAncestor("ProfileQRCode")
local parent = ProfileQRCode.Parent
local React = require(parent.React)
local Dash = require(parent.Dash)

return React.createContext({ fireEvent = Dash.noop })