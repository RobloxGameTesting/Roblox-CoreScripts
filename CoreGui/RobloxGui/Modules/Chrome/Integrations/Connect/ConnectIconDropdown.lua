local Chrome = script:FindFirstAncestor("Chrome")
local CorePackages = game:GetService("CorePackages")

local Service = require(Chrome.Service)
local InExperienceSideSheet = require(CorePackages.Workspace.Packages.InExperienceSideSheet)
local IntegrationIds = InExperienceSideSheet.Constants.IntegrationIds
local registerConnectIntegration = require(script.Parent.registerConnectIntegration)
local isConnectDropdownEnabled = require(script.Parent.isConnectDropdownEnabled)

local connectIntegration
if isConnectDropdownEnabled() then
	connectIntegration = registerConnectIntegration(
		IntegrationIds.ConnectDropdown,
		Service.AvailabilitySignal.Available
	)
end

return connectIntegration