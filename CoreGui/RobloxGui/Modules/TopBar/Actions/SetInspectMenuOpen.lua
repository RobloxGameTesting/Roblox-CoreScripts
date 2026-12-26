local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeMenuOpen = CoreGuiCommon.Flags.FFlagTopBarSignalizeMenuOpen

if FFlagTopBarSignalizeMenuOpen then
	return nil
end
return (makeActionCreator(script.Name, function(inspectMenuOpen)
	return { inspectMenuOpen = inspectMenuOpen }
end))