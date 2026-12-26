local Package = script.Parent.Parent

local getCaptureMetadata = require(Package.Utils.getCaptureMetadata)
local Types = require(Package.Types)

return function(p)
	local captureMetadata = getCaptureMetadata(p)
	if captureMetadata then
		return captureMetadata.unixTimestamp
	end

	return nil
end