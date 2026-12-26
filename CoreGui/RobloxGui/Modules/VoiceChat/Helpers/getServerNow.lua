local CorePackages = game:GetService("CorePackages")

local MockableProxyServices = require(CorePackages.Workspace.Packages.MockableProxyServices)

local function getServerNow()
	local success, result = pcall(function()
		return MockableProxyServices.Workspace:GetServerTimeNow()
	end)
	return if success then result else DateTime.now().UnixTimestamp
end

return getServerNow