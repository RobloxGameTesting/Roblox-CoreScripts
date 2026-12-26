local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)

local AppStorageService = dependencies.AppStorageService
local useDispatch = dependencies.useDispatch
local useSelector = dependencies.useSelector
local useEffectOnce = dependencies.useEffectOnce
local FetchContactImporterParams = require(Package.Networking.FetchContactImporterParams)
local PermissionsProtocol = dependencies.PermissionsProtocol
local useContactImporterConfiguration = require(script.Parent.useContactImporterConfiguration)

return function(p)
	local result = useSelector(function(p)
		return p.LocalUserId
	end)

	local dispatch = useDispatch()

	local function fn()
		dispatch(FetchContactImporterParams(result, PermissionsProtocol.default, AppStorageService))
	end

	local v = useContactImporterConfiguration(p).shouldFetchContactImporterData
		and result
		and result ~= ""
		and result ~= "0"

	useEffectOnce(fn, v)
end