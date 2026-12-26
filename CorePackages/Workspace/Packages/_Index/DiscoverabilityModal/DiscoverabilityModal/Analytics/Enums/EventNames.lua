local parent = script.Parent.Parent.Parent
local dependencies = require(parent.dependencies)
local enumerate = dependencies.enumerate

return enumerate(script.Name, {
	DiscoverabilityModalLoad = "discoverabilityModalLoad",
	DiscoverabilityModalContinue = "discoverabilityModalDiscoverableContinue",
	DiscoverabilityModalClose = "discoverabilityModalDiscoverableClose",
	DiscoverabilityModalRadioButtonClick = "discoverabilityModalRadioButtonClick",
})