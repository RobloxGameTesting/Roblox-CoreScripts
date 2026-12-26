local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local enumerate = dependencies.enumerate

return enumerate(script.Name, {
	InGame = "inGame",
	InStudio = "inStudio",
	Offline = "offline",
	Online = "online",
})