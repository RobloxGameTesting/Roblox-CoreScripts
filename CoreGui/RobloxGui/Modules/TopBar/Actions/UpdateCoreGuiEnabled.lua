local CorePackages = game:GetService("CorePackages")

local parent = script.Parent.Parent
local FFlagTopBarDeprecateCoreGuiRodux = require(parent.Flags.FFlagTopBarDeprecateCoreGuiRodux)

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

if FFlagTopBarDeprecateCoreGuiRodux then
	return nil
end
return (makeActionCreator(script.Name, function(coreGuiType, enabled)
	return {
		coreGuiType = coreGuiType,
		enabled = enabled,
	}
end))