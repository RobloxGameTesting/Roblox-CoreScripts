local Constants = require(script.Parent.Parent.Parent.ContactImporter.Common.Constants)

local engineFeature = game:GetEngineFeature(Constants.UNIVERSAL_APP_CONTACT_IMPORTER_STORAGE_KEYS)
local getFIntContactImporterSyncMinHours = require(script.Parent.Parent.Flags.getFIntContactImporterSyncMinHours)

local ContactImporterSync = {}

function ContactImporterSync:updateSyncTimestamp(object, p: string, p2: number)
	if not engineFeature then
		return
	end
	local success, result = pcall(function()
		return object:GetItem(Constants.LOCAL_STORAGE_KEY_CONTACTS_SYNC)
	end)
	if success then
		local text = ""

		if result == "" then
			text = p .. ":" .. tostring(p2)
		else
			local flag = false

			for text2 in string.gmatch(result or "", "([^,]+)") do
				local parts = string.split(text2, ":")
				local part = parts[1]
				local v = tonumber(parts[2]) or 0
				if part == p then
					flag = true
					v = p2
				end
				local text3 = part .. ":" .. tostring(v)
				if text ~= "" then
					text ..= "," .. text3
				else
					text = text3
				end
			end

			if not flag then
				text ..= "," .. p .. ":" .. tostring(p2)
			end
		end
		pcall(function()
			object:SetItem(Constants.LOCAL_STORAGE_KEY_CONTACTS_SYNC, text)
			object:Flush()
		end)
	end
end

function ContactImporterSync:shouldSyncContacts(object, p: string, p2: number): boolean
	if not engineFeature then
		return true
	end
	local success, result = pcall(function()
		return object:GetItem(Constants.LOCAL_STORAGE_KEY_CONTACTS_SYNC)
	end)
	if not success then
		return true
	end
	local number = 0
	for text in string.gmatch(result or "", "([^,]+)") do
		local parts = string.split(text, ":")
		local part = parts[1]
		if part == p then
			number = tonumber(parts[2])
			break
		end
	end
	local v = getFIntContactImporterSyncMinHours() * 3_600_000
	return v <= p2 - number
end

return ContactImporterSync