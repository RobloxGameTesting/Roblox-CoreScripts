local Constants = require(script.Parent.Parent.Parent.ContactImporter.Common.Constants)

local getFIntContactImporterModalDisplayMaxCount = require(script.Parent.Parent.Flags.getFIntContactImporterModalDisplayMaxCount)

local getFIntContactImporterModalDisplayMinDays = require(script.Parent.Parent.Flags.getFIntContactImporterModalDisplayMinDays)

local engineFeature = game:GetEngineFeature(Constants.UNIVERSAL_APP_CONTACT_IMPORTER_STORAGE_KEYS)

local ContactImporterModalInfo = {}

function ContactImporterModalInfo:isUserOptedInLocalStorage(object, userId): boolean
	if not engineFeature then
		return false
	end

	local success, result = pcall(function()
		return object:GetItem(Constants.LOCAL_STORAGE_KEY_OPTED_IN_USERS)
	end)

	if success then
		for match in string.gmatch(result or "", "([^,]+)") do
			if userId == match then
				return true
			end
		end
	end
	return false
end

function ContactImporterModalInfo:shouldUserSeeModalPotentiallyAgain(object, userId): boolean
	if not engineFeature then
		return true
	end

	local success, result = pcall(function()
		return object:GetItem(Constants.LOCAL_STORAGE_KEY_MODAL_DISPLAY_COUNT)
	end)
	if not success then
		return true
	end
	local number = 0

	for text in string.gmatch(result or "", "([^,]+)") do
		local parts = string.split(text, ":")
		if parts[1] == userId then
			number = tonumber(parts[2]) or 0
			break
		end
	end
	if number <= getFIntContactImporterModalDisplayMaxCount() then
		return true
	end

	local success2, result2 = pcall(function()
		return object:GetItem(Constants.LOCAL_STORAGE_KEY_MODAL_TIMESTAMP)
	end)
	if not success2 then
		return true
	end
	local number2 = 0

	for text in string.gmatch(result2 or "", "([^,]+)") do
		local parts = string.split(text, ":")
		if parts[1] == userId then
			number2 = tonumber(parts[2]) or 0
			break
		end
	end
	local v = getFIntContactImporterModalDisplayMinDays() * 86_400_000
	local unixTimestampMillis = DateTime.now().UnixTimestampMillis
	return unixTimestampMillis >= number2 + v
end

return ContactImporterModalInfo