local Package = script.Parent.Parent.Parent.Parent
local dependencies = require(Package.dependencies)

local Roact = dependencies.Roact
local UIBlox = dependencies.UIBlox
local withLocalization = dependencies.withLocalization

local Images = UIBlox.App.ImageSet.Images
local TextKeys = require(Package.Common.TextKeys)
local ContactsInformationModal = require(Package.ContactsList.Components.ContactsInformationModal)

local ContactsEmptyList = Roact.PureComponent:extend("ContactsEmptyList")

ContactsEmptyList.defaultProps = { errorTextKey = TextKeys.EMPTY_STATE }

function ContactsEmptyList:render()
	local props = self.props

	return withLocalization({ emptyState = props.errorTextKey })(function(p)
		return Roact.createElement(ContactsInformationModal, {
			image = Images["icons/status/oof_xlarge"],
			layoutOrder = props.layoutOrder,
			text = p.emptyState,
		})
	end)
end

return ContactsEmptyList