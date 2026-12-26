local ContactImporter = script:FindFirstAncestor("ContactImporter")

local dependencies = require(ContactImporter.dependencies)
local Constants = require(ContactImporter.Common.Constants)

local getFIntContactImporterUploadContactsMax = require(ContactImporter.Flags.getFIntContactImporterUploadContactsMax)
local getFIntContactImporterUploadContactsMin = require(ContactImporter.Flags.getFIntContactImporterUploadContactsMin)

local RoduxContacts = dependencies.RoduxContacts
local DeviceContact = RoduxContacts.Models.DeviceContact

return function(data)
	local contacts = {}
	local fIntContactImporterUploadContactsMax = getFIntContactImporterUploadContactsMax()
	local fIntContactImporterUploadContactsMin = getFIntContactImporterUploadContactsMin()

	for _, contact in pairs(data.contacts) do
		for _, v in pairs(contact.phonenumber) do
			if fIntContactImporterUploadContactsMax <= #contacts then
				break
			end

			local contact2 = {
				idAssignedByFE = DeviceContact.generateId(contact),
				fields = {
					{
						name = Constants.LAST_NAME,
						value = contact.lastname == nil and "" or tostring(contact.lastname),
					},
					{
						name = Constants.FIRST_NAME,
						value = contact.firstname == nil and "" or tostring(contact.firstname),
					},
					{
						name = Constants.PHONE_NUMBER,

						value = tostring(v):gsub("%s+", ""),
					},
				},
			}
			table.insert(contacts, contact2)
		end
	end

	local contactsCount = #contacts

	if fIntContactImporterUploadContactsMin <= contactsCount then
		return {
			countryCode = data.countryCode,
			contacts = contacts,
			contactsCount = contactsCount,
			source = data.source,
		}
	end
	if fIntContactImporterUploadContactsMin > contactsCount then
		return {
			countryCode = data.countryCode,
			contacts = {},
			contactsCount = contactsCount,
			source = data.source,
		}
	end
	return {
		countryCode = data.countryCode,
		contacts = contacts,
		contactsCount = contactsCount,
		source = data.source,
	}
end