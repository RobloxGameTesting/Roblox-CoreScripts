local cloudClientSessionApi = game:GetEngineFeature("CloudClientSessionApi")

local function getCloudClientService(p)
	if not cloudClientSessionApi then
		return nil
	end
	return ((p or game):GetService("CloudClientService"))
end

return getCloudClientService