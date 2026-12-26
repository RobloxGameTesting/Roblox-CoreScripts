local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")

local getSduiApiStore = require(SduiSharedUtilities.getSduiApiStore)

local SduiInputDataUpdates = {}

function SduiInputDataUpdates.findInputData(input: string, callback)
	local inputData
	getSduiApiStore().forEachInputData(input, function(_, p): boolean
		if callback(p) then
			inputData = p
			return true
		end
		return false
	end)
	return inputData
end

function SduiInputDataUpdates.updateInputDataField(input: string, callback, key: string, callback2)
	local sduiApiStore = getSduiApiStore()
	local result = false
	sduiApiStore.forEachInputData(input, function(p, dict): boolean
		if not callback(dict) then
			return false
		end
		local entry = dict[key]
		if entry ~= nil then
			result = sduiApiStore.setInputDataField(input, p, key, callback2(entry))
		end
		return true
	end)
	return result
end

return SduiInputDataUpdates