local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local GroupService = game:GetService("GroupService")
local GuiService = game:GetService("GuiService")

local React = require(parent2.React)

return React.createContext({
	groupService = GroupService,
	guiService = GuiService,
})