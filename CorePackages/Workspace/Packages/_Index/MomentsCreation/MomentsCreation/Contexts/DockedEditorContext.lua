local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local React = require(parent.React)

return React.createContext({
	setDockedEditorHeight = function(_: number) end,
})