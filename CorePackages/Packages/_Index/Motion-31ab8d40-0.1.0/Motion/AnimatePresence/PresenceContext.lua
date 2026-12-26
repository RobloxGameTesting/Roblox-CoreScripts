local parent = script.Parent.Parent
local parent2 = parent.Parent
local React = require(parent2.React)

return React.createContext({
	isPresent = true,
	id = "",
	onExitComplete = nil,
	passThroughData = nil,
})