local CorePackages = game:GetService("CorePackages")

local parent = script.Parent.Parent
local FFlagTopBarDeprecateDisplayOptionsRodux = require(parent.Flags.FFlagTopBarDeprecateDisplayOptionsRodux)

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

if FFlagTopBarDeprecateDisplayOptionsRodux then
	return nil
end
return (makeActionCreator(script.Name, function(isSmallTouchDevice)
	return { isSmallTouchDevice = isSmallTouchDevice }
end))