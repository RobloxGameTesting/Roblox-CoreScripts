local createEnum = require(script.Parent.createEnum)

local enum = createEnum("ButtonState", {
	"Enabled",
	"Disabled",
})

return enum