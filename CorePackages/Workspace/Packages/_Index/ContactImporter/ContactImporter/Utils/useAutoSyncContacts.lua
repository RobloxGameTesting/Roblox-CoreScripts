local Package = script.Parent.Parent
local parent = Package.Parent
local dependencies = require(Package.dependencies)

local ContactsProtocol = require(parent.ContactsProtocol).ContactsProtocol
local AppStorageService = game:GetService("AppStorageService")

local useSelector = dependencies.useSelector
local useDispatch = dependencies.useDispatch
local useEffectOnce = dependencies.useEffectOnce
local AutoSyncContacts = require(Package.Networking.AutoSyncContacts)

return function(flag: boolean?, p)
	local dispatch = useDispatch()
	local result = useSelector(function(p)
		return p.LocalUserId
	end)

	local v = p or function()
		dispatch(AutoSyncContacts(result, ContactsProtocol.default, AppStorageService))
	end
	useEffectOnce(v, flag)
end