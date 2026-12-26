local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local View = Foundation.View

local useLocalization = require(parent.Localization).Hooks.useLocalization

local function ContactsSyncWarningMessage(props)
	local localization = useLocalization({ message = "Feature.Contacts.Message.ContactsSyncWarning" })

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "size-full-0 auto-y margin-y-small",
	}, {
		text = React.createElement(Text, {
			tag = "auto-y size-full-0 text-align-x-left text-wrap radius-medium bg-action-alert padding-medium stroke-emphasis",
			Text = localization.message,
		}),
	})
end

return ContactsSyncWarningMessage