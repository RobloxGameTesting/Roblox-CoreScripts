local CorePackages = game:GetService("CorePackages")

local function registerInExperienceActions()
	require(CorePackages.Workspace.Packages.SduiSharedContent).registerSharedActions()
	require(CorePackages.Workspace.Packages.ServerDrivenUi).registerDiscoveryActions()
end

return registerInExperienceActions