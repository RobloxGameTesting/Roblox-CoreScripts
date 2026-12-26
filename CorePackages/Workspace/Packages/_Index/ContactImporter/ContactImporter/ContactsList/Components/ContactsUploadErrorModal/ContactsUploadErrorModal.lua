local Package = script.Parent.Parent.Parent.Parent
local dependencies = require(Package.dependencies)

local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local withLocalization = dependencies.withLocalization

local Images = UIBlox.App.ImageSet.Images
local TextKeys = require(Package.Common.TextKeys)
local ContactsInformationModal = require(Package.ContactsList.Components.ContactsInformationModal)

local ContactsUploadErrorModal = Roact.PureComponent:extend("ContactsUploadErrorModal")

function ContactsUploadErrorModal:render()
	return withLocalization({ hasUploadError = TextKeys.UPLOAD_CONTACTS_FAILURE })(function(p)
		return Roact.createElement(ContactsInformationModal, {
			image = Images["icons/status/error_large"],
			text = p.hasUploadError,
		})
	end)
end

return ContactsUploadErrorModal