local PageSessionRodux = script:FindFirstAncestor("PageSessionRodux")
local parent = PageSessionRodux.Parent
local Cryo = require(parent.Cryo)
local DiscoveryTypes = require(parent.DiscoveryTypes)

local SetPageSessionTimestamp = require(PageSessionRodux.SetPageSessionTimestamp)

return function(options, data)
	options = options or {}

	if data.type == SetPageSessionTimestamp.name then
		options = Cryo.Dictionary.join(options, { [data.page] = data.timestamp })
	end

	return options
end