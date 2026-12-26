local parent = script.Parent.Parent.Parent
local getFFlagPassNavigationToContactsRevoked = require(parent.Flags.getFFlagPassNavigationToContactsRevoked)
local ContactsRevokedAccessDialog = require(script.ContactsRevokedAccessDialog)
if getFFlagPassNavigationToContactsRevoked() then
	return require(script.ContactsRevokedAccessDialogEntryPoint)
end
return require(script.ContactsRevokedAccessDialog)