local CorePackages = game:GetService("CorePackages")

local function registerInExperienceComponents()
	require(CorePackages.Workspace.Packages.SduiSharedContent).registerSharedUiComponents()
	require(CorePackages.Workspace.Packages.SduiFoundation).registerFoundationComponents()
	require(CorePackages.Workspace.Packages.ServerDrivenUi).registerDiscoveryUiComponents()
end

return registerInExperienceComponents