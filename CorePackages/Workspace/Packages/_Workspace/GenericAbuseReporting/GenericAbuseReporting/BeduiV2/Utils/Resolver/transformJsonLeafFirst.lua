local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")

local Types = require(GenericAbuseReporting.BeduiV2.Types)

local function transformJsonLeafFirst(list, callback)
	if type(list) == "table" then
		local flag = false
		for k, _ in pairs(list) do
			if type(k) == "number" then
				flag = true
			else
				flag = false
				break
			end
		end

		if flag then
			local list2 = {}
			for _, item in ipairs(list) do
				local transformed = transformJsonLeafFirst(item, callback)
				if transformed ~= nil then
					table.insert(list2, transformed)
				end
			end
			return callback(list2)
		end

		local dict = {}
		for k, item in pairs(list) do
			dict[k] = transformJsonLeafFirst(item, callback)
		end

		return callback(dict)
	end

	return callback(list)
end

return transformJsonLeafFirst