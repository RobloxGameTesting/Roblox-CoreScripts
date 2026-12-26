local Constants = require(script.Parent.Parent.Parent.ContactImporter.Common.Constants)

local engineFeature = game:GetEngineFeature(Constants.UNIVERSAL_APP_CONTACT_IMPORTER_STORAGE_KEYS)

local ContactImporterModalInfoUpdater = {}

function ContactImporterModalInfoUpdater:addSeenCount(object, p: string)
	if not engineFeature then
		return
	end
	local success, result = pcall(function()
		return object:GetItem(Constants.LOCAL_STORAGE_KEY_MODAL_DISPLAY_COUNT)
	end)
	if success then
		local text = ""

		if result == "" then
			text = p .. ":" .. "1"
		else
			local flag = false

			for text2 in string.gmatch(result or "", "([^,]+)") do
				local parts = string.split(text2, ":")
				local part = parts[1]
				local number = tonumber(parts[2]) or 0
				if part == p then
					flag = true
					number += 1
				end
				local text3 = part .. ":" .. tostring(number)
				if text ~= "" then
					text ..= "," .. text3
				else
					text = text3
				end
			end

			if not flag then
				text ..= "," .. p .. ":" .. "1"
			end
		end
		pcall(function()
			object:SetItem(Constants.LOCAL_STORAGE_KEY_MODAL_DISPLAY_COUNT, text)
			object:Flush()
		end)
	end
end

function ContactImporterModalInfoUpdater:updateTimestamp(object, p: string, p2: number)
	if not engineFeature then
		return
	end

	local success, result = pcall(function()
		return object:GetItem(Constants.LOCAL_STORAGE_KEY_MODAL_TIMESTAMP)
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
				local v = parts[2]
				if part == p then
					v = tostring(p2)
					flag = true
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
			object:SetItem(Constants.LOCAL_STORAGE_KEY_MODAL_TIMESTAMP, text)
			object:Flush()
		end)
	end
end

return ContactImporterModalInfoUpdater