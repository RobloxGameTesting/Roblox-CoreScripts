local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local React = require(parent3.React)
local gameInviteModalType = require(parent2.gameInviteModalType)

return (React.createContext({
	isFullHeight = false,
	isFullWidth = false,
	modalSize = UDim2.new(0, 0, 0, 0),
	modalMode = "default",
}))