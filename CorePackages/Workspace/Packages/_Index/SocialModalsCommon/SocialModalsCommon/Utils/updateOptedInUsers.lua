local Constants = require(script.Parent.Parent.Constants)
local engineFeature = game:GetEngineFeature(Constants.UNIVERSAL_APP_CONTACT_IMPORTER_STORAGE_KEYS)

local UpdateOptedInUsers = {}

function UpdateOptedInUsers:clearLocalStorage(object)
	if not engineFeature then
		return
	end
	pcall(function()
		object:SetItem(Constants.LOCAL_STORAGE_KEY_OPTED_IN_USERS, "")
		object:Flush()
	end)
end

function UpdateOptedInUsers:addUserToLocalStorage(object, userId)
	if not engineFeature then
		return
	end

	local success, result = pcall(function()
		return object:GetItem(Constants.LOCAL_STORAGE_KEY_OPTED_IN_USERS)
	end)
	if success then
		local list = { userId }
		if result ~= nil and result ~= "" then
			local v = #list + 1

			for match in string.gmatch(result, "([^,]+)") do
				if match == userId then
					return
				end
				list[v] = match
				v += 1
			end
		end
		local text = table.concat(list, ",")

		text = text:gsub("%s+", "")
		pcall(function()
			object:SetItem(Constants.LOCAL_STORAGE_KEY_OPTED_IN_USERS, text)
			object:Flush()
		end)
	end
end

return UpdateOptedInUsers