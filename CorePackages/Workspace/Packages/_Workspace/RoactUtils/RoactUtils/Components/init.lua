local ProviderContainer = require(script.ProviderContainer)

return {
	ProviderContainer = ProviderContainer,
	createLazyComponent = require(script.createLazyComponent),
}