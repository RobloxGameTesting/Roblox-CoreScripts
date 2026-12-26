local Package = script.Parent.Parent.Parent
local dependencies = require(Package.dependencies)

local React = dependencies.React

local DiscoverabilityContext = require(Package.Components.DiscoverabilityContext.DiscoverabilityContext)

local DiscoverabilityOverlayContainer = require(Package.Components.DiscoverabilityOverlay.DiscoverabilityOverlayContainer)

local function DiscoverabilityOverlayEntryPoint(props)
	return React.createElement(DiscoverabilityContext(DiscoverabilityOverlayContainer), props)
end

return DiscoverabilityOverlayEntryPoint