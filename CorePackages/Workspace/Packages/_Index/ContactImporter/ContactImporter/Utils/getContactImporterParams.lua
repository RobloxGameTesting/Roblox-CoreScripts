local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)
local getDeepValue = dependencies.SocialLibraries.Dictionary.getDeepValue
local RODUX_KEY = require(Package.Common.Constants).RODUX_KEY

return function(p)
	return getDeepValue(p, RODUX_KEY .. "." .. "ShowContactImporterParams") or {}
end