local createEnum = require(script.Parent.createEnum)

local enum = createEnum("RequestType", {
	"None",
	"Asset",
	"Bundle",
	"GamePass",
	"Product",
	"Subscription",
	"AvatarCreationFee",
	"Experience",
	"Look",
	"DeveloperSubscription",
	"RobuxUpsell",
	"VIPServer",
})

return enum