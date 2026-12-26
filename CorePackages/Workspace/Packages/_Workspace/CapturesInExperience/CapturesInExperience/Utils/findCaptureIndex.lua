local Package = script.Parent.Parent

local Types = require(Package.Types)

local getCaptureObject = require(Package.Utils.getCaptureObject)

local function findCaptureIndex(items, options, filePath: string?)
	local localId = options.LocalId

	for k, item in items do
		if filePath and typeof(item) == "table" and item.filePath == filePath then
			return k
		end

		local captureObject = getCaptureObject(item)
		if localId and captureObject and captureObject.LocalId == localId then
			return k
		end
	end

	return nil
end

return findCaptureIndex