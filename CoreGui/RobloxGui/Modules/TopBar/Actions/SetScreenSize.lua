local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeScreenSize = CoreGuiCommon.Flags.FFlagTopBarSignalizeScreenSize

if FFlagTopBarSignalizeScreenSize then
	return nil
end
return (makeActionCreator(script.Name, function(screenSize)
	return { screenSize = screenSize }
end))