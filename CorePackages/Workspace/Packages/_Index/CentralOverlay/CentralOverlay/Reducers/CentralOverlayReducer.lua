local CentralOverlay = script:FindFirstAncestor("CentralOverlay")
local SetCentralOverlay = require(CentralOverlay.Actions.SetCentralOverlay)

return function(p, data)
	p = p or {
		OverlayType = nil,
		Arguments = {},
		Configs = {},
	}

	if data.type == SetCentralOverlay.name then
		p = {
			OverlayType = data.overlayType,
			Arguments = data.arguments and data.arguments or {},
			Configs = data.configs and data.configs or {},
		}
	end

	return p
end