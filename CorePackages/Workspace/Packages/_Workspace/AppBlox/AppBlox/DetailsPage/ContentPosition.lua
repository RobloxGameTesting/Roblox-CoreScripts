local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent
local enumerate = require(parent.enumerate)

return enumerate("ContentPosition", {
	"Left",
	"Right",
})