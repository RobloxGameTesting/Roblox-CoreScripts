local createEnum = require(script.Parent.createEnum)

local enum = createEnum("ItemType", {
	"Asset",
	"GamePass",
	"Product",
	"Bundle",
})

return enum