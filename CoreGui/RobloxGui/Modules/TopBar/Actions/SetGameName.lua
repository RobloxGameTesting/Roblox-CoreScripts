local CorePackages = game:GetService("CorePackages")

local parent = script.Parent.Parent
local FFlagTopBarDeprecateGameInfoRodux = require(parent.Flags.FFlagTopBarDeprecateGameInfoRodux)

local makeActionCreator = require(CorePackages.Packages.Rodux).makeActionCreator

if FFlagTopBarDeprecateGameInfoRodux then
	return nil
end
return (makeActionCreator(script.Name, function(gameName)
	return { gameName = gameName }
end))