local CorePackages = game:GetService("CorePackages")

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

local CoreGuiCommon = require(CorePackages.Workspace.Packages.CoreGuiCommon)
local FFlagTopBarSignalizeKeepOutAreas = CoreGuiCommon.Flags.FFlagTopBarSignalizeKeepOutAreas

if FFlagTopBarSignalizeKeepOutAreas then
	return nil
end
return (makeActionCreator(script.Name, function(id, position, size)
	return {
		id = id,
		position = position,
		size = size,
	}
end))