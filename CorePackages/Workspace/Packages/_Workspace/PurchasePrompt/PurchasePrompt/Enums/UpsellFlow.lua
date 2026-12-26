local createEnum = require(script.Parent.createEnum)

local enum = createEnum("UpsellFlow", {
	"Web",
	"Mobile",
	"Xbox",
	"Unavailable",
	"None",
})

return enum