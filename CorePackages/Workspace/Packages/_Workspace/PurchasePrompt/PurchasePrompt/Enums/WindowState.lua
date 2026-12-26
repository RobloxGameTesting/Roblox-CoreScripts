local createEnum = require(script.Parent.createEnum)

local enum = createEnum("WindowState", {
	"Hidden",
	"Shown",
	"Suspended",
})

return enum